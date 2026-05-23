export interface StatsResponse {
  shortCode: string;
  longUrl: string;
  totalClicks: number;
  analytics: {
    platform: string;
    lastUpdated: string;
  };
}

export interface ApiError {
  error: string;
}
