import AsyncStorage from "@react-native-async-storage/async-storage";

// Preferências de aparência e acessibilidade. São do aparelho, não da conta: ficam fora do
// prefixo `educatech.v1.{usuário}` (clearUserData não as apaga) e nunca vão para o servidor.
export type ThemeChoice = "system" | "light" | "dark";
export type TextScale = 100 | 112 | 125;
export interface Prefs {
  theme: ThemeChoice;
  textScale: TextScale;
  highContrast: boolean;
  reduceMotion: boolean;
}

export const defaultPrefs: Prefs = {
  theme: "system",
  textScale: 100,
  highContrast: false,
  reduceMotion: false,
};

const PREFS_KEY = "educatech.prefs";

// Valor gravado é validado campo a campo: um JSON antigo ou corrompido volta ao padrão.
function parse(stored: string): Prefs {
  let raw: unknown;
  try {
    raw = JSON.parse(stored);
  } catch {
    return defaultPrefs;
  }
  if (typeof raw !== "object" || raw === null) return defaultPrefs;
  const value = raw as Record<string, unknown>;
  return {
    theme:
      value.theme === "light" || value.theme === "dark"
        ? value.theme
        : "system",
    textScale:
      value.textScale === 112 || value.textScale === 125
        ? value.textScale
        : 100,
    highContrast: value.highContrast === true,
    reduceMotion: value.reduceMotion === true,
  };
}

export async function loadPrefs(): Promise<Prefs> {
  const stored = await AsyncStorage.getItem(PREFS_KEY);
  return stored ? parse(stored) : defaultPrefs;
}

export async function savePrefs(prefs: Prefs) {
  await AsyncStorage.setItem(PREFS_KEY, JSON.stringify(prefs));
}
