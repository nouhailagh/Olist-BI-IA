# ==================================================
# PROJET OLIST BI & IA
# ETAPE : AUTOMATISATION DU PIPELINE ETL
# RESPONSABLE : INSAF - DATA ENGINEERING
# ==================================================

import os
import sys
import time
import logging
import subprocess

from pathlib import Path

import psycopg2
from dotenv import load_dotenv


# 1. CONFIGURATION

ROOT_DIR = Path(__file__).resolve().parent.parent

load_dotenv(ROOT_DIR / ".env")

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S"
)

logger = logging.getLogger(__name__)


# 2. CONNEXION POSTGRESQL

def get_connection():

    conn = psycopg2.connect(
        host=os.getenv("DB_HOST", "localhost"),
        port=os.getenv("DB_PORT", "5432"),
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD")
    )

    if conn.info.dbname not in ("olist_bi", "olist_bi_rebuild_test"):
        conn.close()
        raise RuntimeError("Base de donnees incorrecte")

    return conn


# 3. EXECUTION DES FICHIERS SQL

def execute_sql(relative_path):

    file_path = ROOT_DIR / relative_path

    logger.info("Execution : %s", relative_path)

    sql = file_path.read_text(encoding="utf-8-sig")

    conn = get_connection()

    try:

        with conn.cursor() as cursor:
            cursor.execute(sql)

        conn.commit()

        for notice in conn.notices:
            logger.info(notice.strip())

        logger.info("SUCCES : %s", relative_path)

    except Exception:

        conn.rollback()
        raise

    finally:

        conn.close()


# 4. IMPORTATION DES DONNEES KAGGLE

def import_data():

    logger.info("Importation des donnees Kaggle")

    subprocess.run(
        [
            sys.executable,
            str(ROOT_DIR / "scripts/import_postgres.py")
        ],
        cwd=ROOT_DIR,
        check=True
    )

    logger.info("SUCCES : importation des donnees")


# 5. PIPELINE PRINCIPAL

def run_pipeline():

    start_time = time.time()

    logger.info("=" * 55)
    logger.info("DEMARRAGE DU PIPELINE OLIST BI & IA")
    logger.info("=" * 55)

    try:

        # Etape 1 : Creation des tables sources
        execute_sql("sql/creation.sql")

        # Etape 2 : Importation des donnees
        import_data()

        # Etape 3 : Controles qualite
        execute_sql("sql/qualite.sql")

        # Etape 4 : Nettoyage et transformation
        execute_sql("sql/staging.sql")

        # Etape 5 : Creation du Data Warehouse
        execute_sql("sql/datawarehouse.sql")

        # Etape 6 : Chargement ETL
        execute_sql("sql/etl.sql")

        # Etape 7 : Validation finale
        execute_sql("tests/validation.sql")

        duration = time.time() - start_time

        logger.info("=" * 55)
        logger.info("PIPELINE TERMINE AVEC SUCCES")
        logger.info("Duree totale : %.2f secondes", duration)
        logger.info("=" * 55)

    except Exception:

        logger.exception("ECHEC DU PIPELINE")
        sys.exit(1)


# 6. POINT D'ENTREE

if __name__ == "__main__":
    run_pipeline()