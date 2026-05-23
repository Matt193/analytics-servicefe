import { StatsResponse, ApiError } from '@/types';

const API_URL = process.env.NEXT_PUBLIC_API_URL;

if (!API_URL) {
  console.warn('[WARN] NEXT_PUBLIC_API_URL no está configurada');
}

export async function getStats(
  shortCode: string
): Promise<StatsResponse> {
  if (!API_URL) {
    throw new Error(
      'La URL del API no está configurada'
    );
  }

  const response = await fetch(
    `${API_URL}/stats/${shortCode}`
  );

  if (!response.ok) {
    const error: ApiError =
      await response.json();

    throw new Error(
      error.error ||
        'Error al obtener estadísticas'
    );
  }

  return response.json();
}