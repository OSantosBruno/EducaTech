// O prazo continua sendo do servidor; ticks e retorno ao app usam o mesmo relógio corrigido.
export function assessmentSecondsRemaining(deadline, offset, now) {
  return Math.max(0, Math.ceil((deadline - now - offset) / 1000));
}

// Um controle por sessão: bloqueio síncrono antes de qualquer await, independente do busy global.
export function createAssessmentSubmission() {
  let inFlight = false;
  let completed = false;
  let automaticAttempted = false;
  return {
    get inFlight() {
      return inFlight;
    },
    get completed() {
      return completed;
    },
    begin(automatic) {
      if (inFlight || completed || (automatic && automaticAttempted)) return false;
      if (automatic) automaticAttempted = true;
      inFlight = true;
      return true;
    },
    finish(succeeded) {
      inFlight = false;
      completed = succeeded;
    },
  };
}
