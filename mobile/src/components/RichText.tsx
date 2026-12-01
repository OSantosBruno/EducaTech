import React, { useMemo, useState } from "react";
import { Alert, Linking, Platform, ScrollView, Text, View } from "react-native";
import RenderHTML, {
  defaultSystemFonts,
  isDomElement,
  type CustomBlockRenderer,
  type CustomMixedRenderer,
  type MixedStyleRecord,
  type TRenderEngineConfig,
} from "@native-html/render";
import type { ContentFormat } from "../types";
import { useStyles, useTheme } from "./theme";
import { fonts, space, text } from "./tokens";

interface RichTextProps {
  raw: string;
  contentFormat: ContentFormat;
  html: string | null;
}

const allowedTags: Record<string, true> = {
  p: true, br: true, h2: true, h3: true, h4: true, h5: true, h6: true,
  strong: true, em: true, ul: true, ol: true, li: true, blockquote: true,
  pre: true, code: true, hr: true, a: true,
};
const codeFont = Platform.OS === "ios" ? "Menlo" : "monospace";
const systemFonts = [...defaultSystemFonts, ...Object.values(fonts), codeFont];
const selectableText = { selectable: true };

// The API sanitizes Markdown. This native allowlist additionally refuses all
// resource elements and attributes outside that textual contract.
const ignoreDomNode: TRenderEngineConfig["ignoreDomNode"] = (node) => {
  if (!isDomElement(node)) return node.type !== "text";
  if (allowedTags[node.name] !== true) return true;
  return Object.keys(node.attribs).some((attribute) =>
    node.name === "a"
      ? attribute !== "href" && attribute !== "title"
      : node.name === "ol"
        ? attribute !== "start"
        : true,
  );
};

function linkFailure() {
  Alert.alert(
    "Não foi possível abrir o link",
    "Somente links HTTPS completos podem ser abertos. Se o endereço estiver correto, tente novamente mais tarde.",
  );
}

async function openLink(href: string) {
  try {
    const url = new URL(href);
    if (href.slice(0, 8).toLowerCase() !== "https://" ||
        url.protocol !== "https:" || !url.hostname) {
      linkFailure();
      return;
    }
    await Linking.openURL(url.href);
  } catch {
    linkFailure();
  }
}

const renderersProps = {
  a: {
    onPress: (_event: unknown, _href: string, attributes: Record<string, string>) => {
      void openLink(attributes.href);
    },
  },
};

const PreRenderer: CustomBlockRenderer = ({ TDefaultRenderer, ...props }) => (
  <ScrollView
    horizontal
    style={{ width: "100%" }}
    contentContainerStyle={{ minWidth: "100%" }}
    accessibilityLabel="Bloco de código. Role na horizontal para ler linhas longas."
  >
    <TDefaultRenderer
      {...props}
      textProps={{ ...props.textProps, selectable: true }}
      viewProps={{ ...props.viewProps, style: [props.viewProps.style, { flexShrink: 0 }] }}
    />
  </ScrollView>
);

const HeadingRenderer: CustomMixedRenderer = ({ TDefaultRenderer, ...props }) => (
  <TDefaultRenderer
    {...props}
    textProps={{ ...props.textProps, accessibilityRole: "header", selectable: true }}
  />
);

const renderers = {
  pre: PreRenderer,
  h2: HeadingRenderer,
  h3: HeadingRenderer,
  h4: HeadingRenderer,
  h5: HeadingRenderer,
  h6: HeadingRenderer,
};

function MarkdownContent({ html }: { html: string }) {
  const { palette, size } = useTheme();
  const [width, setWidth] = useState(0);
  const source = useMemo(() => ({ html }), [html]);
  const baseStyle = useMemo(() => ({
    fontFamily: fonts.body,
    fontSize: size(text.md),
    lineHeight: size(24),
    color: palette.ink,
  }), [palette, size]);
  const tagsStyles = useMemo<MixedStyleRecord>(() => {
    const heading = {
      fontFamily: fonts.displaySemiBold,
      fontWeight: "normal" as const,
      color: palette.ink,
      marginTop: space[4],
      marginBottom: space[2],
    };
    return {
      p: { marginTop: 0, marginBottom: space[3] },
      h2: { ...heading, fontSize: size(text.lg), lineHeight: size(26) },
      h3: { ...heading, fontSize: size(text.md), lineHeight: size(24) },
      h4: { ...heading, fontSize: size(text.md), lineHeight: size(24) },
      h5: { ...heading, fontSize: size(text.sm), lineHeight: size(22) },
      h6: { ...heading, fontSize: size(text.sm), lineHeight: size(22) },
      strong: { fontFamily: fonts.bodyBold, fontWeight: "normal" },
      em: { fontStyle: "italic" },
      ul: { marginTop: 0, marginBottom: space[3], paddingLeft: space[6] },
      ol: { marginTop: 0, marginBottom: space[3], paddingLeft: space[6] },
      li: { marginBottom: space[1] },
      blockquote: {
        marginLeft: 0,
        marginRight: 0,
        paddingLeft: space[3],
        borderLeftWidth: 1,
        borderLeftColor: palette.line,
        color: palette.inkMuted,
      },
      pre: {
        fontFamily: codeFont,
        fontSize: size(text.sm),
        lineHeight: size(22),
        backgroundColor: palette.paper,
        padding: space[3],
        marginTop: 0,
        marginBottom: space[3],
        whiteSpace: "pre",
      },
      code: {
        fontFamily: codeFont,
        fontSize: size(text.sm),
        backgroundColor: palette.paper,
      },
      hr: {
        borderColor: palette.line,
        borderTopWidth: 1,
        marginVertical: space[3],
      },
      a: { color: palette.violet, textDecorationLine: "underline" },
    };
  }, [palette, size]);

  return (
    <View
      style={{ alignSelf: "stretch", minWidth: 0, maxWidth: "100%" }}
      onLayout={(event) => setWidth(event.nativeEvent.layout.width)}
    >
      {width > 0 && (
        <RenderHTML
          contentWidth={width}
          source={source}
          baseStyle={baseStyle}
          tagsStyles={tagsStyles}
          systemFonts={systemFonts}
          defaultTextProps={selectableText}
          enableCSSInlineProcessing={false}
          ignoreDomNode={ignoreDomNode}
          renderers={renderers}
          renderersProps={renderersProps}
        />
      )}
    </View>
  );
}

export function RichText({ raw, contentFormat, html }: RichTextProps) {
  const styles = useStyles();
  if (contentFormat !== "markdown") {
    return <Text selectable style={styles.body}>{raw}</Text>;
  }
  if (typeof html !== "string") {
    return (
      <Text accessibilityRole="alert" accessibilityLiveRegion="polite" style={styles.notice}>
        Não foi possível exibir o conteúdo formatado. Conecte-se à internet e abra esta tela novamente.
      </Text>
    );
  }
  return <MarkdownContent html={html} />;
}
