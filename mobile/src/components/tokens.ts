// Tokens de design da EducaTech: a mesma tabela existe na Web (frontend/tokens.css).
// O teste tooling/tests/unit/tokens.test.mjs falha se os valores divergirem.
export const colors = {
  violet: "#6d28d9",
  violetStrong: "#5b21b6",
  violetSoft: "#ede9fe",
  ink: "#1f1d2b",
  inkMuted: "#5b5870",
  line: "#e4e1ee",
  paper: "#f6f5fa",
  surface: "#ffffff",
  signal: "#0f766e",
  signalSoft: "#ccfbf1",
  success: "#15803d",
  successSoft: "#dcfce7",
  warning: "#b45309",
  warningSoft: "#fef3c7",
  danger: "#b91c1c",
  dangerSoft: "#fee2e2",
  onViolet: "#ffffff",
  courseViolet: "#6d28d9",
  courseIndigo: "#4338ca",
  courseBlue: "#1d4ed8",
  courseTeal: "#0f766e",
  courseGreen: "#15803d",
  courseAmber: "#b45309",
  courseRose: "#be123c",
  courseSlate: "#475569",
} as const;

// Tema escuro: as mesmas funções, com contraste AA sobre a superfície escura (as cores das disciplinas não mudam).
export const darkColors = {
  violet: "#a78bfa",
  violetStrong: "#c4b5fd",
  violetSoft: "#2e2459",
  ink: "#ece9f6",
  inkMuted: "#b4b0c8",
  line: "#36324b",
  paper: "#12101c",
  surface: "#1c1a29",
  signal: "#2dd4bf",
  signalSoft: "#10393a",
  success: "#4ade80",
  successSoft: "#13301f",
  warning: "#fbbf24",
  warningSoft: "#3a2b0b",
  danger: "#f87171",
  dangerSoft: "#3b1616",
  onViolet: "#12101c",
} as const;

// Chaves de cor e ícone aceitas para a capa das disciplinas (mesma lista da API e da Web).
export const courseColors = ["violet", "indigo", "blue", "teal", "green", "amber", "rose", "slate"] as const;
export const courseIcons = ["book-open", "code-xml", "database", "palette", "cpu", "cloud", "network", "brain"] as const;

// Nomes registrados com expo-font (App.tsx); cada peso é um arquivo, porque o Android não varia o peso sozinho.
export const fonts = {
  displaySemiBold: "Sora-SemiBold",
  displayBold: "Sora-Bold",
  body: "DMSans-Regular",
  bodyMedium: "DMSans-Medium",
  bodyBold: "DMSans-Bold",
} as const;

export const text = { sm: 14, md: 16, lg: 18, xl: 24, "2xl": 32 } as const;
export const space = { 1: 4, 2: 8, 3: 12, 4: 16, 6: 24, 8: 32, 12: 48 } as const;
export const radius = { control: 8, card: 12, pill: 999 } as const;
export const targetMin = 44;
