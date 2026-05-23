'use client';

import { useState } from 'react';
import { StatsSearch } from '@/components/StatsSearch';
import { StatsCard } from '@/components/StatsCard';
import { getStats } from '@/lib/api';
import { StatsResponse } from '@/types';
import { AlertCircle, Loader2 } from 'lucide-react';

export default function Home() {
  const [stats, setStats] = useState<StatsResponse | null>(null);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSearch = async (shortCode: string) => {
    setIsLoading(true);
    setError(null);
    setStats(null);

    try {
      const data = await getStats(shortCode);
      setStats(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error desconocido');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <main className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 py-12 px-4">
      <div className="max-w-4xl mx-auto">
        {/* Header */}
        <div className="text-center mb-12">
          <h1 className="text-4xl font-bold text-gray-800 mb-4">
            📊 Estadísticas de URLs
          </h1>
          <p className="text-gray-600 text-lg">
            Consulta las estadísticas de tus URLs acortadas
          </p>
        </div>

        {/* Search */}
        <div className="flex justify-center mb-8">
          <StatsSearch onSearch={handleSearch} isLoading={isLoading} />
        </div>

        {/* Error */}
        {error && (
          <div className="max-w-md mx-auto mb-8 p-4 bg-red-50 border border-red-200 rounded-lg flex items-start gap-3">
            <AlertCircle className="w-5 h-5 text-red-600 flex-shrink-0 mt-0.5" />
            <p className="text-red-700">{error}</p>
          </div>
        )}

        {/* Loading */}
        {isLoading && (
          <div className="flex justify-center items-center py-12">
            <Loader2 className="w-8 h-8 text-blue-600 animate-spin" />
            <span className="ml-3 text-gray-600">Cargando estadísticas...</span>
          </div>
        )}

        {/* Stats Card */}
        {stats && !isLoading && (
          <div className="max-w-2xl mx-auto">
            <StatsCard stats={stats} />
          </div>
        )}

        {/* Initial State */}
        {!stats && !isLoading && !error && (
          <div className="text-center py-12">
            <p className="text-gray-500 text-lg">
              Ingresa un código corto para ver sus estadísticas
            </p>
          </div>
        )}
      </div>
    </main>
  );
}
