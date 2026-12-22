
from database import get_connection


def test_database_connection():
    try:
        with get_connection() as connection:
            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT
                        current_database(),
                        current_user,
                        version();
                """)

                result = cursor.fetchone()

                print("=" * 60)
                print("POSTGRESQL CONNECTION SUCCESSFUL")
                print("=" * 60)
                print("Database:", result[0])
                print("User:", result[1])
                print("Version:", result[2].split(",")[0])

    except Exception as error:
        print("DATABASE CONNECTION FAILED")
        print("Error:", error)


if __name__ == "__main__":
    test_database_connection()
