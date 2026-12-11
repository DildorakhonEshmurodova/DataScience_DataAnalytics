# Superset sozlamalari (docker-compose.yml bu faylni konteynerga ulaydi)
SECRET_KEY = "lab-superset-uzgartiring-bu-uzun-tasodifiy-matn-2026"   # o'quv uchun; haqiqiy loyihada o'zgartiring
SQLALCHEMY_DATABASE_URI = "postgresql+psycopg2://superset:superset@metadb:5432/superset"
# Maxsus talab: oddiy http (localhost) da ishlashi uchun
TALISMAN_ENABLED = False
WTF_CSRF_ENABLED = True
