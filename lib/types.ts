export type Rider = {
  id: string;
  name: string;
  team: string | null;
  country: string | null;
  uci_rank_2026: number | null;
  excluded_from_draft: boolean;
};

export type LeagueTeam = {
  id: string;
  name: string;
  owner_name: string;
  points: number;
  counted_riders: number;
};
