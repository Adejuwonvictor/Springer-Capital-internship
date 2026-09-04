from pii_masker import get_logger

logger = get_logger("demo_app")


def handle_signup(name, email, phone, account_id):
    # Deliberately logging PII-shaped fields here - this is the "developer
    # mistake" scenario. The masking filter attached in pii_masker.py should
    # catch this automatically, so it never reaches the log file in raw form.
    logger.info(
        f"New signup: name={name} email={email} phone={phone} account_id={account_id}"
    )
    logger.info("Signup completed successfully")


if __name__ == "__main__":
    handle_signup(
        name="Jane Doe",
        email="jane.doe@example.com",
        phone="+1-555-123-4567",
        account_id="ACC-999888",
    )
