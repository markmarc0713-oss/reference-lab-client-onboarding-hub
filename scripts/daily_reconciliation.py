import mysql.connector
from datetime import datetime

def run_daily_reconciliation():
    conn = mysql.connector.connect(
        host="127.0.0.1",
        port=3310,
        user="root",
        password="rootpassword",
        database="reference_lab_hub"
    )
    cursor = conn.cursor(dictionary=True)

    print("=" * 72)
    print(f"REFERENCE LAB DAILY ORDER FUNNEL RECONCILIATION ({datetime.now().strftime('%Y-%m-%d %H:%M:%S')})")
    print("=" * 72)

    cursor.execute("SELECT * FROM vw_daily_order_reconciliation;")
    rows = cursor.fetchall()
    print(f"{'Clinic ID':<22} | {'Accepted':<10} | {'Rejected':<10} | {'Total Inbound':<15}")
    print("-" * 72)
    for r in rows:
        print(f"{r['clinic_id']:<22} | {r['accepted_orders']:<10} | {r['rejected_orders']:<10} | {r['total_inbound_orders']:<15}")

    print("\n" + "=" * 72)
    print("REJECTED ORDER EXCEPTIONS BREAKDOWN (ACTION REQUIRED)")
    print("=" * 72)
    cursor.execute("""
        SELECT clinic_id, transaction_id, local_test_code, icd10_code, reject_reason, created_at
        FROM rejected_order_exceptions
        ORDER BY created_at DESC;
    """)
    exceptions = cursor.fetchall()
    if not exceptions:
        print("No rejected orders found today.")
    else:
        for ex in exceptions:
            print(f"[{ex['created_at']}] {ex['clinic_id']} | TX: {ex['transaction_id']} | Code: {ex['local_test_code']} | Reason: {ex['reject_reason']}")

    cursor.close()
    conn.close()

if __name__ == "__main__":
    run_daily_reconciliation()
