import json
import os


def handler(event, context):
    del context

    response_body = {
        "message": "Consumer serverless scaffold is ready.",
        "request_context": event.get("requestContext", {}),
        "table_name": os.getenv("TABLE_NAME", ""),
        "assets_bucket_name": os.getenv("ASSETS_BUCKET_NAME", ""),
    }

    return {
        "statusCode": 200,
        "headers": {
            "Content-Type": "application/json",
        },
        "body": json.dumps(response_body),
    }
