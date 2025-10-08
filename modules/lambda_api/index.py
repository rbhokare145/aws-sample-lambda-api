import boto3
import os

def handler(event, context):
    table_name = os.environ.get('DYNAMODB_TABLE')
    dynamodb = boto3.resource('dynamodb')
    table = dynamodb.Table(table_name)
    # Example: get all items (scan)
    response = table.scan()
    return {
        'statusCode': 200,
        'body': str(response.get('Items', []))
    }
