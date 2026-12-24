
"""
Projet : Olist BI & IA
Responsable : Insaf - Data Engineering
Objectif : Importation automatique des CSV dans PostgreSQL
"""

import os
import csv
from pathlib import Path

import kagglehub
import psycopg2
from psycopg2 import sql
from dotenv import load_dotenv


# 1. Configuration
ROOT_DIR = Path(__file__).resolve().parents[1]
load_dotenv(ROOT_DIR / ".env")

DATASET = os.getenv(
    "KAGGLE_DATASET",
    "olistbr/brazilian-ecommerce"
)


# 2. Correspondance entre les CSV et les tables SRC
TABLES = {
    "olist_customers_dataset.csv": "customers",
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "payments",
    "olist_order_reviews_dataset.csv": "reviews",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv": "category_translation",
    "olist_geolocation_dataset.csv": "geolocation"
}


# 3. Recuperation du dataset
def download_dataset():
    print("Recuperation du dataset Olist...")

    path = Path(kagglehub.dataset_download(DATASET))

    print("Dataset disponible :", path)

    return path


# 4. Connexion a PostgreSQL
def get_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        connect_timeout=10
    )


# 5. Importation d'un fichier CSV
def import_csv(cursor, csv_path, table_name):

    print(f"\nImportation : {csv_path.name}")

    if not csv_path.is_file():
        raise FileNotFoundError(csv_path)

    # Lecture des colonnes du CSV
    with open(csv_path, "r", encoding="utf-8-sig", newline="") as file:
        columns = next(csv.reader(file))

    # Verification des colonnes PostgreSQL
    cursor.execute("""
        SELECT column_name
        FROM information_schema.columns
        WHERE table_schema = 'src'
          AND table_name = %s
        ORDER BY ordinal_position;
    """, (table_name,))

    db_columns = [row[0] for row in cursor.fetchall()]

    if columns != db_columns:
        raise ValueError(
            f"Colonnes incompatibles : {table_name}\n"
            f"CSV : {columns}\n"
            f"PostgreSQL : {db_columns}"
        )

    # Vider la table pour eviter les doublons
    cursor.execute(
        sql.SQL("TRUNCATE TABLE {}.{}").format(
            sql.Identifier("src"),
            sql.Identifier(table_name)
        )
    )

    # Importation rapide avec COPY
    copy_query = sql.SQL("""
        COPY {}.{} ({})
        FROM STDIN
        WITH (FORMAT CSV, HEADER TRUE)
    """).format(
        sql.Identifier("src"),
        sql.Identifier(table_name),
        sql.SQL(", ").join(
            sql.Identifier(col) for col in columns
        )
    )

    with open(csv_path, "r", encoding="utf-8-sig", newline="") as file:
        cursor.copy_expert(
            copy_query.as_string(cursor),
            file
        )

    # Verification du nombre de lignes
    cursor.execute(
        sql.SQL("SELECT COUNT(*) FROM {}.{}").format(
            sql.Identifier("src"),
            sql.Identifier(table_name)
        )
    )

    count = cursor.fetchone()[0]

    print(f"src.{table_name} : {count:,} lignes importees")

    return count


# 6. Execution principale
def main():

    conn = None
    results = {}

    try:
        dataset_path = download_dataset()

        conn = get_connection()
        print("\nConnexion PostgreSQL reussie !")

        with conn.cursor() as cursor:

            cursor.execute("SELECT current_database();")

            if cursor.fetchone()[0] not in ("olist_bi", "olist_bi_rebuild_test"):
                raise ValueError("Base de donnees incorrecte.")

            for filename, table_name in TABLES.items():

                csv_path = dataset_path / filename

                results[table_name] = import_csv(
                    cursor,
                    csv_path,
                    table_name
                )

        # Validation de toutes les importations
        conn.commit()

        print("\n" + "=" * 50)
        print("IMPORTATION TERMINEE AVEC SUCCES")
        print("=" * 50)

        for table, count in results.items():
            print(f"{table:25} : {count:,}")

        print(f"\nTotal : {sum(results.values()):,} lignes")

    except Exception as error:

        if conn is not None:
            conn.rollback()

        print("\nErreur :", error)
        print("Importation annulee.")

        raise SystemExit(1)

    finally:

        if conn is not None:
            conn.close()
            print("Connexion PostgreSQL fermee.")


if __name__ == "__main__":
    main()
