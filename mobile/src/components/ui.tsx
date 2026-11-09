import React, { useEffect, useRef, useState } from "react";
import {
  Animated,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
  type StyleProp,
  type TextInputProps,
  type ViewStyle,
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";
import { useNavigation } from "@react-navigation/native";
import { useApp } from "../app-context";
import { Icon, type IconName } from "./icon";
import {
  courseAppearance,
  onCourseColor,
  useStyles,
  useTheme,
  useThemedStyles,
  type Theme,
} from "./theme";
import { fonts, radius, space, targetMin, text } from "./tokens";

// Contorno visível quando o controle recebe foco (teclado, controle externo ou leitor de tela).
function useFocusRing() {
  const [focused, setFocused] = useState(false);
  return {
    focused,
    onFocus: () => setFocused(true),
    onBlur: () => setFocused(false),
  };
}

const localStyles = ({ palette: p, size }: Theme) =>
  StyleSheet.create({
    inverse: { backgroundColor: p.surface, borderColor: p.surface },
    pressed: { opacity: 0.85 },
    row: {
      minHeight: 56,
      flexDirection: "row",
      alignItems: "center",
      gap: space[3],
      paddingVertical: space[2],
      paddingHorizontal: space[2],
      borderRadius: radius.control,
      borderWidth: 2,
      borderColor: "transparent",
    },
    rowPressed: { backgroundColor: p.paper },
    rowText: { flex: 1, gap: 2 },
    rowTitle: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.md),
      lineHeight: size(22),
      color: p.ink,
    },
    rowTitleStrong: { fontFamily: fonts.bodyBold },
    badge: {
      position: "absolute",
      top: 4,
      right: 2,
      minWidth: 18,
      height: 18,
      paddingHorizontal: 4,
      borderRadius: radius.pill,
      backgroundColor: p.danger,
      alignItems: "center",
      justifyContent: "center",
    },
    badgeText: {
      fontFamily: fonts.bodyBold,
      fontSize: 11,
      lineHeight: 14,
      color: p.surface,
    },
    choice: {
      flex: 1,
      minHeight: targetMin,
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "center",
      gap: space[2],
      padding: space[2],
      borderRadius: radius.control,
      borderWidth: 2,
      borderColor: p.line,
      backgroundColor: p.surface,
    },
    choiceSelected: { borderColor: p.violet, backgroundColor: p.violetSoft },
    choiceText: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.sm),
      color: p.ink,
      textAlign: "center",
      flexShrink: 1,
    },
    track: {
      width: 44,
      height: 26,
      borderRadius: radius.pill,
      padding: 3,
      backgroundColor: p.inkMuted,
    },
    trackOn: { backgroundColor: p.violet },
    thumb: {
      width: 20,
      height: 20,
      borderRadius: radius.pill,
      backgroundColor: p.surface,
    },
    thumbOn: { alignSelf: "flex-end" },
    offline: {
      flexDirection: "row",
      alignItems: "center",
      alignSelf: "flex-start",
      gap: space[2],
      paddingHorizontal: space[3],
      paddingVertical: space[1],
      borderRadius: radius.pill,
      backgroundColor: p.warningSoft,
    },
    offlineText: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.sm),
      color: p.ink,
    },
    inverseTrack: { backgroundColor: "rgba(255,255,255,0.25)" },
    inverseFill: { backgroundColor: p.surface },
    skeletonTitle: { height: 18, width: "60%" },
    skeletonLine: { height: 12, width: "90%" },
    skeletonShort: { height: 12, width: "75%" },
    badgeBox: {
      borderRadius: radius.control,
      alignItems: "center",
      justifyContent: "center",
    },
    empty: { alignItems: "center", paddingVertical: space[8] },
    emptyText: { textAlign: "center", color: p.inkMuted },
    headerRow: { flexDirection: "row", alignItems: "center" },
  });

// Botão com área de toque ≥ 44 e contorno visível no foco.
// Uma única ação principal (violeta) por tela; as demais usam `secondary`.
export function Button({
  title,
  onPress,
  secondary = false,
  inverse = false,
  disabled = false,
  icon,
  accessibilityLabel,
  accessibilityHint,
}: {
  title: string;
  onPress: () => void;
  secondary?: boolean;
  // Botão claro sobre o cartão violeta "Continue de onde parou".
  inverse?: boolean;
  disabled?: boolean;
  icon?: IconName;
  accessibilityLabel?: string;
  accessibilityHint?: string;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const { palette } = useTheme();
  const ring = useFocusRing();
  const textColor =
    inverse || secondary ? palette.violetStrong : palette.onViolet;
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={accessibilityLabel}
      accessibilityHint={accessibilityHint}
      accessibilityState={{ disabled }}
      disabled={disabled}
      onPress={onPress}
      onFocus={ring.onFocus}
      onBlur={ring.onBlur}
      style={({ pressed }) => [
        styles.button,
        secondary && styles.secondary,
        inverse && local.inverse,
        disabled && styles.disabled,
        pressed && local.pressed,
        ring.focused && styles.focused,
      ]}
    >
      {icon && <Icon name={icon} size={20} color={textColor} />}
      <Text style={[styles.buttonText, { color: textColor }]}>{title}</Text>
    </Pressable>
  );
}

export function Card({
  children,
  style,
}: {
  children: React.ReactNode;
  style?: StyleProp<ViewStyle>;
}) {
  const styles = useStyles();
  return <View style={[styles.card, style]}>{children}</View>;
}

// Campo com rótulo visível, lido também pelo leitor de tela.
export function Field({
  label,
  ...input
}: { label: string } & Omit<TextInputProps, "style" | "accessibilityLabel">) {
  const styles = useStyles();
  const { palette } = useTheme();
  const [focused, setFocused] = useState(false);
  return (
    <View style={styles.stack}>
      <Text style={styles.label}>{label}</Text>
      <TextInput
        placeholderTextColor={palette.inkMuted}
        {...input}
        accessibilityLabel={label}
        onFocus={(event) => {
          setFocused(true);
          input.onFocus?.(event);
        }}
        onBlur={(event) => {
          setFocused(false);
          input.onBlur?.(event);
        }}
        style={[styles.input, focused && styles.inputFocused]}
      />
    </View>
  );
}

export function Heading({ children }: { children: React.ReactNode }) {
  const styles = useStyles();
  return (
    <Text accessibilityRole="header" style={styles.heading}>
      {children}
    </Text>
  );
}

export function Title({ children }: { children: React.ReactNode }) {
  const styles = useStyles();
  return (
    <Text accessibilityRole="header" style={styles.title}>
      {children}
    </Text>
  );
}

// Estrutura comum das telas: faixa de estado, aviso anunciado ao leitor de tela e rodapé.
// `focus` (modo foco da atividade) tira a frase de boas-vindas e o rodapé.
export function ScreenLayout({
  children,
  eyebrow,
  focus = false,
}: {
  children: React.ReactNode;
  eyebrow?: string;
  focus?: boolean;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const { palette } = useTheme();
  const { message, offline, session } = useApp();
  return (
    <SafeAreaView style={styles.root} edges={["bottom", "left", "right"]}>
      <ScrollView
        contentContainerStyle={styles.container}
        keyboardShouldPersistTaps="handled"
      >
        {session && offline ? (
          <View style={local.offline}>
            <Icon name="triangle-alert" size={16} color={palette.warning} />
            <Text style={local.offlineText}>Leitura offline</Text>
          </View>
        ) : focus ? null : (
          <Text style={styles.eyebrow}>
            {eyebrow ?? "Seu caminho, seu ritmo"}
          </Text>
        )}
        {message ? (
          <Text
            accessibilityRole="alert"
            accessibilityLiveRegion="polite"
            style={styles.notice}
          >
            {message}
          </Text>
        ) : null}
        {children}
        {focus ? null : (
          <Text style={styles.footer}>
            EducaTech SAAI · Educação que inclui
          </Text>
        )}
      </ScrollView>
    </SafeAreaView>
  );
}

// Barra de progresso (cor signal), com o valor lido pelo leitor de tela.
export function ProgressBar({
  value,
  label,
  inverse = false,
}: {
  value: number;
  label: string;
  // Sobre o cartão violeta: trilho translúcido e preenchimento claro.
  inverse?: boolean;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const clamped = Math.max(0, Math.min(100, Math.round(value)));
  return (
    <View
      accessible
      accessibilityRole="progressbar"
      accessibilityLabel={label}
      accessibilityValue={{
        min: 0,
        max: 100,
        now: clamped,
        text: `${clamped}%`,
      }}
      style={[styles.progressTrack, inverse && local.inverseTrack]}
    >
      <View
        style={[
          styles.progressFill,
          { width: `${clamped}%` },
          inverse && local.inverseFill,
        ]}
      />
    </View>
  );
}

// Esqueleto de carregamento: blocos no formato dos cartões.
// Pulsa devagar; com movimento reduzido (app ou sistema), fica parado.
export function Skeleton({
  count = 3,
  label = "Carregando",
}: {
  count?: number;
  label?: string;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const { reduceMotion } = useTheme();
  const opacity = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    if (reduceMotion) {
      opacity.setValue(1);
      return;
    }
    const pulse = Animated.loop(
      Animated.sequence([
        Animated.timing(opacity, {
          toValue: 0.55,
          duration: 700,
          useNativeDriver: true,
        }),
        Animated.timing(opacity, {
          toValue: 1,
          duration: 700,
          useNativeDriver: true,
        }),
      ]),
    );
    pulse.start();
    return () => pulse.stop();
  }, [reduceMotion, opacity]);
  return (
    <View
      accessible
      accessibilityRole="progressbar"
      accessibilityLabel={label}
      accessibilityState={{ busy: true }}
      style={styles.stack}
    >
      {Array.from({ length: count }, (_, index) => (
        <Animated.View key={index} style={[styles.card, { opacity }]}>
          <View style={[styles.skeleton, local.skeletonTitle]} />
          <View style={[styles.skeleton, local.skeletonLine]} />
          <View style={[styles.skeleton, local.skeletonShort]} />
        </Animated.View>
      ))}
    </View>
  );
}

// Capa da disciplina: quadrado na cor da disciplina com o ícone em branco.
export function CourseBadge({
  color,
  icon,
  size = 40,
}: {
  color?: string | null;
  icon?: string | null;
  size?: number;
}) {
  const local = useThemedStyles(localStyles);
  const appearance = courseAppearance(color, icon);
  return (
    <View
      style={[
        local.badgeBox,
        { width: size, height: size, backgroundColor: appearance.background },
      ]}
    >
      <Icon
        name={appearance.icon}
        size={Math.round(size * 0.55)}
        color={onCourseColor}
      />
    </View>
  );
}

// Linha tocável de lista (disciplina, resultado de busca, notificação), com seta à direita.
export function RowLink({
  title,
  subtitle,
  leading,
  trailing,
  onPress,
  accessibilityLabel,
  accessibilityHint,
  strong = false,
}: {
  title: string;
  subtitle?: string;
  leading?: React.ReactNode;
  trailing?: React.ReactNode;
  onPress: () => void;
  accessibilityLabel?: string;
  accessibilityHint?: string;
  strong?: boolean;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const { palette } = useTheme();
  const ring = useFocusRing();
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={
        accessibilityLabel ?? (subtitle ? `${title}. ${subtitle}` : title)
      }
      accessibilityHint={accessibilityHint}
      onPress={onPress}
      onFocus={ring.onFocus}
      onBlur={ring.onBlur}
      style={({ pressed }) => [
        local.row,
        pressed && local.rowPressed,
        ring.focused && styles.focused,
      ]}
    >
      {leading}
      <View style={local.rowText}>
        <Text style={[local.rowTitle, strong && local.rowTitleStrong]}>
          {title}
        </Text>
        {subtitle ? <Text style={styles.muted}>{subtitle}</Text> : null}
      </View>
      {trailing}
      <Icon name="chevron-right" size={20} color={palette.inkMuted} />
    </Pressable>
  );
}

function ChoiceOption({
  label,
  icon,
  checked,
  onPress,
}: {
  label: string;
  icon?: IconName;
  checked: boolean;
  onPress: () => void;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const { palette } = useTheme();
  const ring = useFocusRing();
  return (
    <Pressable
      accessibilityRole="radio"
      accessibilityLabel={label}
      accessibilityState={{ checked }}
      onPress={onPress}
      onFocus={ring.onFocus}
      onBlur={ring.onBlur}
      style={[
        local.choice,
        checked && local.choiceSelected,
        ring.focused && styles.focused,
      ]}
    >
      {icon && <Icon name={icon} size={18} color={palette.ink} />}
      <Text style={local.choiceText}>{label}</Text>
    </Pressable>
  );
}

// Escolha única (botões de opção lado a lado), com estado lido pelo leitor de tela.
export function ChoiceGroup<T extends string | number>({
  label,
  options,
  value,
  onChange,
}: {
  label: string;
  options: { value: T; label: string; icon?: IconName }[];
  value: T;
  onChange: (value: T) => void;
}) {
  const styles = useStyles();
  return (
    <View style={styles.stack}>
      <Text style={styles.label}>{label}</Text>
      <View
        accessibilityRole="radiogroup"
        accessibilityLabel={label}
        style={styles.row}
      >
        {options.map((option) => (
          <ChoiceOption
            key={String(option.value)}
            label={option.label}
            icon={option.icon}
            checked={option.value === value}
            onPress={() => onChange(option.value)}
          />
        ))}
      </View>
    </View>
  );
}

// Liga/desliga com rótulo e descrição; a linha inteira é o alvo de toque.
export function Toggle({
  label,
  description,
  value,
  onChange,
}: {
  label: string;
  description?: string;
  value: boolean;
  onChange: (value: boolean) => void;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const ring = useFocusRing();
  return (
    <Pressable
      accessibilityRole="switch"
      accessibilityLabel={label}
      accessibilityHint={description}
      accessibilityState={{ checked: value }}
      onPress={() => onChange(!value)}
      onFocus={ring.onFocus}
      onBlur={ring.onBlur}
      style={[local.row, ring.focused && styles.focused]}
    >
      <View style={local.rowText}>
        <Text style={local.rowTitle}>{label}</Text>
        {description ? <Text style={styles.muted}>{description}</Text> : null}
      </View>
      <View style={[local.track, value && local.trackOn]}>
        <View style={[local.thumb, value && local.thumbOn]} />
      </View>
    </Pressable>
  );
}

// Lista vazia: ícone e frase curta.
export function EmptyState({
  icon,
  message,
}: {
  icon: IconName;
  message: string;
}) {
  const styles = useStyles();
  const local = useThemedStyles(localStyles);
  const { palette } = useTheme();
  return (
    <View style={[styles.card, local.empty]}>
      <Icon name={icon} size={28} color={palette.inkMuted} />
      <Text style={[styles.body, local.emptyText]}>{message}</Text>
    </View>
  );
}

function HeaderButton({
  icon,
  label,
  onPress,
  children,
}: {
  icon?: IconName;
  label: string;
  onPress: () => void;
  children?: React.ReactNode;
}) {
  const styles = useStyles();
  const { palette } = useTheme();
  const ring = useFocusRing();
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      onPress={onPress}
      onFocus={ring.onFocus}
      onBlur={ring.onBlur}
      style={[styles.headerAction, ring.focused && styles.focused]}
    >
      {icon && <Icon name={icon} size={22} color={palette.ink} />}
      {children}
    </Pressable>
  );
}

// Canto direito do cabeçalho: busca, notificações (com o total de não lidas) e perfil, nesta ordem.
export function HeaderActions() {
  const { session, unread } = useApp();
  const navigation = useNavigation();
  const local = useThemedStyles(localStyles);
  if (!session) return null;
  return (
    <View style={local.headerRow}>
      <HeaderButton
        icon="search"
        label="Buscar"
        onPress={() => navigation.navigate("Search")}
      />
      <HeaderButton
        icon="bell"
        label={
          unread === null ? "Notificações" : `Notificações, ${unread} não lidas`
        }
        onPress={() => navigation.navigate("Notifications")}
      >
        {unread ? (
          <View style={local.badge}>
            <Text style={local.badgeText}>{unread > 99 ? "99+" : unread}</Text>
          </View>
        ) : null}
      </HeaderButton>
      <ProfileShortcut />
    </View>
  );
}

// Atalho do perfil: iniciais do usuário, abre o perfil (onde fica "Sair da conta").
export function ProfileShortcut() {
  const { session } = useApp();
  const styles = useStyles();
  const navigation = useNavigation();
  if (!session) return null;
  const initials = session.user.name
    .split(" ")
    .map((part) => part[0])
    .slice(0, 2)
    .join("");
  return (
    <HeaderButton
      label={`${session.user.name}: perfil e configurações`}
      onPress={() => navigation.navigate("Profile")}
    >
      <Text style={styles.link}>{initials}</Text>
    </HeaderButton>
  );
}
