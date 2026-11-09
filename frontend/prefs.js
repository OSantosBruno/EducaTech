// Preferências de aparência e acessibilidade, salvas só neste aparelho (decisão do grupo).
// Carregado no <head> antes dos estilos para o tema escuro não "piscar" claro ao abrir.
// Nada é gravado enquanto a pessoa não muda uma opção em "Perfil e configurações".
(() => {
  const KEY = "educatech.prefs";
  const defaults = { theme: "system", text: "100", contrast: false, motion: false };
  const read = () => {
    try {
      return { ...defaults, ...JSON.parse(localStorage.getItem(KEY) || "{}") };
    } catch {
      return { ...defaults };
    }
  };
  const dark = matchMedia("(prefers-color-scheme: dark)");
  const apply = (prefs) => {
    const root = document.documentElement;
    const theme = prefs.theme === "system" ? (dark.matches ? "dark" : "light") : prefs.theme;
    root.dataset.theme = theme;
    root.dataset.text = ["100", "112", "125"].includes(String(prefs.text)) ? String(prefs.text) : "100";
    root.dataset.contrast = prefs.contrast ? "more" : "normal";
    root.dataset.motion = prefs.motion ? "reduce" : "normal";
  };
  apply(read());
  // Tema "do sistema" acompanha a troca feita no sistema operacional com a página aberta.
  dark.addEventListener("change", () => apply(read()));
  window.educatechPrefs = {
    read,
    save(changes) {
      const next = { ...read(), ...changes };
      localStorage.setItem(KEY, JSON.stringify(next));
      apply(next);
      return next;
    },
  };
})();
