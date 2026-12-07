import type { ScoreInput } from "@/models/admin-games";

/** Who covered the spread. */
export type GameResult = "favorite" | "underdog" | "push";

const MAX_SCORE = 999;

/** Who covered, from the scores and spread (spread 0 is a pick'em). */
export function coverResult(
  favoriteScore: number,
  underdogScore: number,
  spread: number,
): GameResult {
  const margin = favoriteScore - underdogScore;
  if (margin > spread) return "favorite";
  if (margin < spread) return "underdog";
  return "push";
}

/**
 * Reads the score form: favoriteScore, underdogScore (both required) and
 * result ("favorite" | "underdog" | "push"; defaults to the result by the
 * score). Saving a score makes the game final.
 */
export function parseScoreForm(
  formData: FormData,
  spread: number,
): { score: ScoreInput } | { error: string } {
  const text = (name: string) => {
    const value = formData.get(name);
    return typeof value === "string" ? value.trim() : "";
  };
  const scoreOf = (name: string) => {
    const value = text(name);
    if (!value) return null;
    const n = Number(value);
    return Number.isInteger(n) && n >= 0 && n <= MAX_SCORE ? n : NaN;
  };

  const favoriteScore = scoreOf("favoriteScore");
  const underdogScore = scoreOf("underdogScore");
  if (Number.isNaN(favoriteScore) || Number.isNaN(underdogScore)) {
    return { error: `Scores must be whole numbers from 0 to ${MAX_SCORE}.` };
  }
  if (favoriteScore === null || underdogScore === null) {
    return { error: "Enter both final scores." };
  }

  const chosen = text("result");
  const result =
    chosen === "favorite" || chosen === "underdog" || chosen === "push"
      ? chosen
      : coverResult(favoriteScore, underdogScore, spread);

  return { score: { favoriteScore, underdogScore, result } };
}
