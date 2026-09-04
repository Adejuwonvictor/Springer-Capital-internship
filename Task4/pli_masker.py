import logging
import re

PII_PATTERNS = {
    "email": re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}"),
    "phone": re.compile(r"\+?\d[\d\-\s()]{7,}\d"),
    "account_id": re.compile(r"\bACC-\d{6,}\b"),
}


class PIIMaskingFilter(logging.Filter):
    def filter(self, record):
        message = record.getMessage()
        for label, pattern in PII_PATTERNS.items():
            message = pattern.sub(f"[MASKED_{label.upper()}]", message)
        record.msg = message
        record.args = ()  # message is already fully built, nothing left to fill in
        return True  # True = "yes, still log this message" (just now it's masked)


def get_logger(name="app"):
    """
    Call this instead of logging.getLogger() directly, anywhere in your app.
    It hands back a logger that already has the masking filter attached.
    """
    logger = logging.getLogger(name)
    if logger.handlers:
        return logger  # already set up, don't double-attach handlers

    logger.setLevel(logging.INFO)

    handler = logging.StreamHandler()
    handler.addFilter(PIIMaskingFilter())
    handler.setFormatter(
        logging.Formatter("%(asctime)s %(levelname)s %(name)s: %(message)s")
    )

    logger.addHandler(handler)
    return logger
