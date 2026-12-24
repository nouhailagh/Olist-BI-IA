import os
import argparse
from pathlib import Path

import joblib
import numpy as np
import pandas as pd

from dotenv import load_dotenv, parser
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL


ROOT = Path(__file__).resolve().parents[1]
DATA_DIR = ROOT / "data" / "processed"
SQL_DIR = ROOT / "modeling"

load_dotenv(ROOT / ".env")


def main():

    parser = argparse.ArgumentParser()

    parser.add_argument(
        "--db",
        default="olist_bi_test",
        choices=["olist_bi_test", "olist_bi_rebuild_test", "olist_bi"]
    )

    parser.add_argument(
        "--confirm-production",
        action="store_true"
    )

    args = parser.parse_args()

    if args.db == "olist_bi" and not args.confirm_production:
        parser.error(
            "Ajouter --confirm-production pour utiliser olist_bi."
        )

    print("=== PIPELINE MACHINE LEARNING ===")
    print("Base cible :", args.db)

    # 1. Connexion PostgreSQL

    # 1. Connexion PostgreSQL
    engine = create_engine(
        URL.create(
            drivername="postgresql+psycopg2",
            username=os.getenv("DB_USER", "postgres"),
            password=os.getenv("DB_PASSWORD"),
            host=os.getenv("DB_HOST", "localhost"),
            port=int(os.getenv("DB_PORT", "5432")),
            database=args.db
        )
    )

    # 2. Chargement du modele et du dataset historique
    modele = joblib.load(
        DATA_DIR / "decision_tree_final.joblib"
    )

    ml_data = joblib.load(
        DATA_DIR / "dataset_ml.joblib"
    )

    features = list(modele.feature_names_in_)

    train_ids = set(
        ml_data["metadata_train"]["order_id"]
    )

    test_ids = set(
        ml_data["metadata_test"]["order_id"]
    )

    if train_ids & test_ids:
        raise ValueError("Chevauchement Train/Test.")

    print("Modele Decision Tree charge.")

    try:
        with engine.begin() as conn:

            database = conn.execute(
                text("SELECT current_database()")
            ).scalar_one()

            if database != args.db:
                raise ValueError("Base incorrecte.")

            # 3. Reconstruction des objets ML
            for fichier in [
                "vue_apprentissage.sql",
                "vue_scoring.sql",
                "create_table_predictions.sql"
            ]:
                conn.exec_driver_sql(
                    (SQL_DIR / fichier).read_text(
                        encoding="utf-8-sig"
                    )
                )
                print(fichier, ": OK")

            # 4. Extraction des commandes
            df = pd.read_sql_query(
                text("SELECT * FROM dw.vue_scoring"),
                conn
            )

            if df.empty:
                raise ValueError("Vue scoring vide.")

            if df["order_id"].duplicated().any():
                raise ValueError("Commandes dupliquees.")

            if df[["order_id", "livraison_ts"]].isna().any().any():
                raise ValueError("Metadonnees manquantes.")

            print("Commandes a analyser :", len(df))

            # 5. Preparation des variables
            X = df[features].copy()

            if X.isna().any().any():
                raise ValueError("Variables manquantes.")

            X = X.astype(
                ml_data["X_train"].dtypes.to_dict()
            )

            # 6. Generation des predictions
            classes = modele.predict(X)

            indice = list(modele.classes_).index(1)

            probabilites = modele.predict_proba(X)[:, indice]

            if not np.isfinite(probabilites).all():
                raise ValueError("Scores invalides.")

            if not np.isin(classes, [0, 1]).all():
                raise ValueError("Classes invalides.")

            if not ((probabilites >= 0) &
                    (probabilites <= 1)).all():
                raise ValueError("Scores hors limites.")

            # 7. Construction du resultat final
            scores = pd.DataFrame({
                "order_id": df["order_id"],
                "livraison_ts": df["livraison_ts"],
                "score_mecontentement": probabilites,
                "classe_predite": classes,
                "modele": "Decision Tree"
            })

            scores["ensemble"] = np.select(
                [
                    scores["order_id"].isin(train_ids),
                    scores["order_id"].isin(test_ids)
                ],
                [
                    "Entrainement",
                    "Test"
                ],
                default="Hors evaluation"
            )

            # 8. Remplacement transactionnel
            conn.execute(
                text("DELETE FROM dw.score_mecontentement")
            )

            scores.to_sql(
                "score_mecontentement",
                con=conn,
                schema="dw",
                if_exists="append",
                index=False,
                chunksize=1000,
                method="multi"
            )

            # 9. Reconstruction de la vue Power BI
            conn.exec_driver_sql(
                (SQL_DIR / "vue_evaluation_ml.sql")
                .read_text(encoding="utf-8-sig")
            )

            # 10. Validation PostgreSQL
            nombre = conn.execute(
                text("""
                    SELECT COUNT(*)
                    FROM dw.score_mecontentement
                """)
            ).scalar_one()

            if nombre != len(scores):
                raise ValueError("Insertion incomplete.")

            evaluation = conn.execute(
                text("""
                    SELECT COUNT(*)
                    FROM dw.vue_evaluation_ml
                """)
            ).scalar_one()

            if evaluation != len(test_ids):
                raise ValueError("Jeu de test incomplet.")

            alertes = int(scores["classe_predite"].sum())

            print("\n=== RESULTATS ML ===")
            print("Predictions :", nombre)
            print("Avec alerte :", alertes)
            print("Sans alerte :", nombre - alertes)
            print("Commandes de test :", evaluation)
            print(
                "Taux alertes :",
                round(100 * alertes / nombre, 2),
                "%"
            )

            print("\nRepartition des ensembles :")
            print(scores["ensemble"].value_counts())

        print("\nPIPELINE ML EXECUTE AVEC SUCCES.")

    finally:
        engine.dispose()


if __name__ == "__main__":
    main()