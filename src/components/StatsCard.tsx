'use client';

import { StatsResponse } from '@/types';
import { ExternalLink, MousePointerClick, Database, Clock } from 'lucide-react';
import { cn } from '@/lib/utils';

interface StatsCardProps {
  stats: StatsResponse;
  className?: string;
}

export function StatsCard({ stats, className }: StatsCardProps) {
  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleString('es-ES', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  };

  return (
    <div className={cn('bg-white rounded-lg shadow-lg p-6 border border-gray-200', className)}>
      <div className="space-y-4">
        {/* Header */}
        <div className="flex items-center justify-between border-b pb-4">
          <h2 className="text-2xl font-bold text-gray-800">
            Código: <span className="text-blue-600">{stats.shortCode}</span>
          </h2>
          <span className="px-3 py-1 bg-green-100 text-green-800 text-sm font-medium rounded-full">
            Activo
          </span>
        </div>

        {/* URL Original */}
        <div className="space-y-2">
          <div className="flex items-center gap-2 text-gray-600">
            <ExternalLink className="w-4 h-4" />
            <span className="font-medium">URL Original:</span>
          </div>
          <a
            href={stats.longUrl}
            target="_blank"
            rel="noopener noreferrer"
            className="block text-blue-600 hover:text-blue-800 break-all text-sm bg-gray-50 p-3 rounded-md"
          >
            {stats.longUrl}
          </a>
        </div>

        {/* Estadísticas */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {/* Total Clicks */}
          <div className="bg-blue-50 rounded-lg p-4">
            <div className="flex items-center gap-2 text-blue-700 mb-2">
              <MousePointerClick className="w-5 h-5" />
              <span className="font-medium">Total de Clics</span>
            </div>
            <p className="text-3xl font-bold text-blue-900">{stats.totalClicks}</p>
          </div>

          {/* Plataforma */}
          <div className="bg-purple-50 rounded-lg p-4">
            <div className="flex items-center gap-2 text-purple-700 mb-2">
              <Database className="w-5 h-5" />
              <span className="font-medium">Plataforma</span>
            </div>
            <p className="text-lg font-semibold text-purple-900">{stats.analytics.platform}</p>
          </div>
        </div>

        {/* Última actualización */}
        <div className="flex items-center gap-2 text-gray-500 text-sm bg-gray-50 p-3 rounded-md">
          <Clock className="w-4 h-4" />
          <span>Última actualización: {formatDate(stats.analytics.lastUpdated)}</span>
        </div>
      </div>
    </div>
  );
}
