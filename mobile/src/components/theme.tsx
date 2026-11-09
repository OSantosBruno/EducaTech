import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { AccessibilityInfo, StyleSheet, useColorScheme } from "react-native";
import { defaultPrefs, loadPrefs, savePrefs, type Prefs } from "../prefs";
import type { IconName } from "./icon-data";
import {
  colors,
  courseColors,
  courseIcons,
  darkColors,
  fonts,
  radius,
  space,
  targetMin,
  text,
} from "./tokens";

// Paleta ativa: as funções de cor dos tokens (claro ou escuro) e a cor do contorno de foco.
export type Palette = { [K in keyof typeof darkColors]: string } & {
  focus: string;
};

function paletteFor(dark: boolean, highContrast: boolean): Palette {
  const base = dark ? darkColors : colors;
  const palette: Palette = { ...base, focus: base.ink };
  // Alto contraste: texto secundário passa a ter a cor do principal e as bordas ficam visíveis.
  return highContrast
    ? { ...palette, inkMuted: base.ink, line: base.inkMuted }
    : palette;
}

// Estilos comuns do app, recalculados quando o tema ou o tamanho do texto mudam.
function makeStyles(p: Palette, size: (value: number) => number) {
  return StyleSheet.create({
    root: { flex: 1, backgroundColor: p.paper },
    center: { flex: 1, alignItems: "center", justifyContent: "center" },
    container: {
      padding: space[4],
      paddingTop: space[6],
      gap: space[4],
      paddingBottom: space[12],
    },
    title: {
      fontFamily: fonts.displayBold,
      fontSize: size(text.xl),
      lineHeight: size(32),
      color: p.ink,
    },
    heading: {
      fontFamily: fonts.displaySemiBold,
      fontSize: size(text.lg),
      lineHeight: size(26),
      color: p.ink,
    },
    eyebrow: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.sm),
      lineHeight: size(20),
      color: p.violet,
    },
    body: {
      fontFamily: fonts.body,
      fontSize: size(text.md),
      lineHeight: size(24),
      color: p.ink,
    },
    muted: {
      fontFamily: fonts.body,
      fontSize: size(text.sm),
      lineHeight: size(20),
      color: p.inkMuted,
    },
    strong: { fontFamily: fonts.bodyBold, color: p.ink },
    card: {
      padding: space[4],
      backgroundColor: p.surface,
      borderWidth: 1,
      borderColor: p.line,
      borderRadius: radius.card,
      gap: space[3],
    },
    stat: {
      fontFamily: fonts.displayBold,
      fontSize: size(text.xl),
      lineHeight: size(32),
      color: p.violet,
    },
    button: {
      minHeight: targetMin,
      paddingVertical: space[2],
      paddingHorizontal: space[4],
      borderRadius: radius.control,
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "center",
      gap: space[2],
      backgroundColor: p.violet,
      borderWidth: 2,
      borderColor: p.violet,
    },
    buttonText: {
      fontFamily: fonts.bodyBold,
      fontSize: size(text.md),
      lineHeight: size(22),
      color: p.onViolet,
      textAlign: "center",
      flexShrink: 1,
    },
    secondary: { backgroundColor: p.surface, borderColor: p.line },
    secondaryText: { color: p.violetStrong },
    disabled: { opacity: 0.5 },
    focused: { borderColor: p.focus },
    label: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.sm),
      lineHeight: size(20),
      color: p.ink,
    },
    input: {
      backgroundColor: p.surface,
      borderWidth: 1,
      borderColor: p.inkMuted,
      borderRadius: radius.control,
      paddingHorizontal: space[3],
      paddingVertical: space[2],
      fontFamily: fonts.body,
      fontSize: size(text.md),
      color: p.ink,
      minHeight: targetMin,
    },
    inputFocused: { borderColor: p.violet, borderWidth: 2 },
    notice: {
      padding: space[3],
      backgroundColor: p.violetSoft,
      color: p.ink,
      borderRadius: radius.control,
      overflow: "hidden",
      fontFamily: fonts.body,
      fontSize: size(text.md),
      lineHeight: size(24),
    },
    headerAction: {
      minHeight: targetMin,
      minWidth: targetMin,
      alignItems: "center",
      justifyContent: "center",
      borderWidth: 2,
      borderColor: "transparent",
      borderRadius: radius.control,
    },
    link: {
      fontFamily: fonts.bodyBold,
      fontSize: size(text.md),
      color: p.violet,
    },
    option: {
      minHeight: targetMin,
      padding: space[3],
      flexDirection: "row",
      alignItems: "center",
      gap: space[3],
      backgroundColor: p.surface,
      borderWidth: 2,
      borderColor: p.line,
      borderRadius: radius.control,
    },
    selected: { borderColor: p.violet, backgroundColor: p.violetSoft },
    correct: {
      fontFamily: fonts.bodyBold,
      fontSize: size(text.md),
      color: p.success,
    },
    incorrect: {
      fontFamily: fonts.bodyBold,
      fontSize: size(text.md),
      color: p.danger,
    },
    pill: {
      alignSelf: "flex-start",
      paddingHorizontal: space[3],
      paddingVertical: space[1],
      borderRadius: radius.pill,
      overflow: "hidden",
      backgroundColor: p.violetSoft,
      color: p.violetStrong,
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.sm),
    },
    row: { flexDirection: "row", gap: space[3], alignItems: "center" },
    between: {
      flexDirection: "row",
      gap: space[3],
      alignItems: "center",
      justifyContent: "space-between",
    },
    grow: { flex: 1 },
    stack: { gap: space[2] },
    image: { width: "100%", height: 220 },
    divider: { height: 1, backgroundColor: p.line },
    progressTrack: {
      height: 8,
      borderRadius: radius.pill,
      backgroundColor: p.line,
      overflow: "hidden",
    },
    progressFill: { height: "100%", backgroundColor: p.signal },
    skeleton: { backgroundColor: p.line, borderRadius: radius.control },
    footer: {
      fontFamily: fonts.body,
      fontSize: size(text.sm),
      color: p.inkMuted,
      textAlign: "center",
      marginTop: space[6],
    },
  });
}

export type AppStyles = ReturnType<typeof makeStyles>;

export interface Theme {
  palette: Palette;
  dark: boolean;
  prefs: Prefs;
  // Movimento reduzido pela preferência do app ou pela configuração do sistema.
  reduceMotion: boolean;
  ready: boolean;
  size: (value: number) => number;
  styles: AppStyles;
  setPrefs: (change: Partial<Prefs>) => Promise<void>;
}

const ThemeContext = createContext<Theme | null>(null);

export function ThemeProvider({ children }: { children: React.ReactNode }) {
  const system = useColorScheme();
  const [prefs, setPrefsState] = useState<Prefs>(defaultPrefs);
  const [ready, setReady] = useState(false);
  const [systemReduceMotion, setSystemReduceMotion] = useState(false);
  const latest = useRef(prefs);

  useEffect(() => {
    let active = true;
    loadPrefs()
      // Sem leitura do armazenamento, o app segue com o padrão (tema do sistema, texto 100%).
      .catch(() => defaultPrefs)
      .then((loaded) => {
        if (!active) return;
        latest.current = loaded;
        setPrefsState(loaded);
        setReady(true);
      });
    void AccessibilityInfo.isReduceMotionEnabled().then((enabled) => {
      if (active) setSystemReduceMotion(enabled);
    });
    const subscription = AccessibilityInfo.addEventListener(
      "reduceMotionChanged",
      setSystemReduceMotion,
    );
    return () => {
      active = false;
      subscription.remove();
    };
  }, []);

  // A mudança vale na hora; a gravação é devolvida para a tela avisar se falhar.
  const setPrefs = useCallback((change: Partial<Prefs>) => {
    const next = { ...latest.current, ...change };
    latest.current = next;
    setPrefsState(next);
    return savePrefs(next);
  }, []);

  const value = useMemo<Theme>(() => {
    const dark =
      prefs.theme === "dark" || (prefs.theme === "system" && system === "dark");
    const palette = paletteFor(dark, prefs.highContrast);
    const scale = prefs.textScale / 100;
    const size = (value: number) => Math.round(value * scale);
    return {
      palette,
      dark,
      prefs,
      reduceMotion: prefs.reduceMotion || systemReduceMotion,
      ready,
      size,
      styles: makeStyles(palette, size),
      setPrefs,
    };
  }, [prefs, system, systemReduceMotion, ready, setPrefs]);

  return (
    <ThemeContext.Provider value={value}>{children}</ThemeContext.Provider>
  );
}

export function useTheme() {
  const context = useContext(ThemeContext);
  if (!context)
    throw new Error("useTheme precisa estar dentro de ThemeProvider.");
  return context;
}

export function useStyles() {
  return useTheme().styles;
}

// Estilos próprios de uma tela. A fábrica deve ser declarada fora do componente.
export function useThemedStyles<T>(factory: (theme: Theme) => T): T {
  const theme = useTheme();
  return useMemo(() => factory(theme), [theme, factory]);
}

// Capa da disciplina: chave de cor/ícone da API, com padrão para chaves desconhecidas ou cache antigo.
type CourseColor = (typeof courseColors)[number];
type CourseIcon = (typeof courseIcons)[number];
const courseHex: Record<CourseColor, string> = {
  violet: colors.courseViolet,
  indigo: colors.courseIndigo,
  blue: colors.courseBlue,
  teal: colors.courseTeal,
  green: colors.courseGreen,
  amber: colors.courseAmber,
  rose: colors.courseRose,
  slate: colors.courseSlate,
};
const isCourseColor = (value: string): value is CourseColor =>
  (courseColors as readonly string[]).includes(value);
const isCourseIcon = (value: string): value is CourseIcon =>
  (courseIcons as readonly string[]).includes(value);

export function courseAppearance(
  color?: string | null,
  icon?: string | null,
): { background: string; icon: IconName } {
  return {
    background: courseHex[color && isCourseColor(color) ? color : "violet"],
    icon: icon && isCourseIcon(icon) ? icon : "book-open",
  };
}

// Ícone sobre a capa colorida: branco nos dois temas (as cores das disciplinas não mudam).
export const onCourseColor = colors.onViolet;
