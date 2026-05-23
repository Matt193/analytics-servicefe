import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { GetCommand } from '@aws-sdk/lib-dynamodb';
import { DynamoDBClient } from '@aws-sdk/client-dynamodb';
import { DynamoDBDocumentClient } from '@aws-sdk/lib-dynamodb';

const region = process.env.AWS_REGION || 'us-east-1';

const client = new DynamoDBClient({
  region,
});

const dynamoDb = DynamoDBDocumentClient.from(client, {
  marshallOptions: {
    removeUndefinedValues: true,
    convertClassInstanceToMap: true,
  },
});

const TABLE_NAME = process.env.TABLE_NAME;

// CORS temporalmente abiertos para pruebas
const corsHeaders = {
  'Content-Type': 'application/json',
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': '*',
  'Access-Control-Allow-Headers': '*',
};

export const handler = async (
  event: any
): Promise<APIGatewayProxyResult> => {
  console.log('[INFO] EVENT:', JSON.stringify(event, null, 2));

  // Compatibilidad REST API + HTTP API
  const method =
    event?.requestContext?.http?.method ||
    event?.httpMethod ||
    'UNKNOWN';

  console.log('[INFO] METHOD:', method);

  // Manejo OPTIONS
  if (method === 'OPTIONS') {
    console.log('[INFO] OPTIONS REQUEST DETECTED');

    return {
      statusCode: 200,
      headers: corsHeaders,
      body: JSON.stringify({
        message: 'CORS OK',
      }),
    };
  }

  const shortCode =
    event?.pathParameters?.shortCode;

  console.log(
    `[INFO] [STATS] Solicitud para código: ${shortCode}`
  );

  try {
    if (!TABLE_NAME) {
      console.error(
        '[ERROR] TABLE_NAME no configurada'
      );

      return {
        statusCode: 500,
        headers: corsHeaders,
        body: JSON.stringify({
          error:
            'TABLE_NAME no configurada',
        }),
      };
    }

    if (!shortCode) {
      return {
        statusCode: 400,
        headers: corsHeaders,
        body: JSON.stringify({
          error:
            'shortCode es requerido',
        }),
      };
    }

    // Buscar registro
    const response = await dynamoDb.send(
      new GetCommand({
        TableName: TABLE_NAME,
        Key: {
          shortCode,
        },
      })
    );

    console.log(
      '[INFO] Dynamo response:',
      JSON.stringify(response, null, 2)
    );

    if (!response.Item) {
      return {
        statusCode: 404,
        headers: corsHeaders,
        body: JSON.stringify({
          error:
            'Código no encontrado',
        }),
      };
    }

    const {
      longUrl,
      clicks = 0,
      createdAt,
    } = response.Item;

    return {
      statusCode: 200,
      headers: corsHeaders,
      body: JSON.stringify({
        success: true,
        shortCode,
        longUrl,
        totalClicks: clicks,
        createdAt,
        analytics: {
          platform: 'AWS DynamoDB',
          lastUpdated:
            new Date().toISOString(),
        },
      }),
    };
  } catch (error: any) {
    console.error(
      '[ERROR] Error obteniendo estadísticas:',
      error
    );

    return {
      statusCode: 500,
      headers: corsHeaders,
      body: JSON.stringify({
        error:
          'Error interno del servidor',
        details:
          error?.message || 'Unknown error',
      }),
    };
  }
};