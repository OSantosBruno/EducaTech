import test from "node:test";
import assert from "node:assert/strict";
import {
  assessmentSecondsRemaining,
  createAssessmentSubmission,
} from "../../../mobile/src/assessment-timer.mjs";

test("o prazo usa o relógio do servidor e arredonda apenas segundos ainda disponíveis", () => {
  assert.equal(assessmentSecondsRemaining(120_000, 30_000, 85_001), 5);
  assert.equal(assessmentSecondsRemaining(120_000, 30_000, 89_999), 1);
  assert.equal(assessmentSecondsRemaining(120_000, 30_000, 90_000), 0);
  assert.equal(assessmentSecondsRemaining(120_000, -30_000, 149_001), 1);
  assert.equal(assessmentSecondsRemaining(120_000, -30_000, 150_000), 0);
});

test("retornar após uma pausa recalcula o prazo sem depender dos ticks perdidos", () => {
  assert.equal(assessmentSecondsRemaining(120_000, 30_000, 60_000), 30);
  assert.equal(assessmentSecondsRemaining(120_000, 30_000, 180_000), 0);
});

test("envio manual em andamento bloqueia toque rápido e envio automático concorrentes", () => {
  const submission = createAssessmentSubmission();
  assert.equal(submission.begin(false), true);
  assert.equal(submission.inFlight, true);
  assert.equal(submission.begin(false), false);
  assert.equal(submission.begin(true), false);
  submission.finish(true);
  assert.equal(submission.inFlight, false);
  assert.equal(submission.completed, true);
  assert.equal(submission.begin(false), false);
  assert.equal(submission.begin(true), false);
});

test("falha automática libera reenvio manual, mas nunca outro retry automático", () => {
  const submission = createAssessmentSubmission();
  assert.equal(submission.begin(true), true);
  assert.equal(submission.begin(true), false);
  assert.equal(submission.begin(false), false);
  submission.finish(false);
  assert.equal(submission.inFlight, false);
  assert.equal(submission.completed, false);
  assert.equal(submission.begin(true), false);
  assert.equal(submission.begin(false), true);
  assert.equal(submission.begin(false), false);
  submission.finish(false);
  assert.equal(submission.begin(true), false);
  assert.equal(submission.begin(false), true);
  submission.finish(true);
  assert.equal(submission.begin(false), false);
});

test("falha manual não consome a tentativa automática que aguardava o envio terminar", () => {
  const submission = createAssessmentSubmission();
  assert.equal(submission.begin(false), true);
  assert.equal(submission.begin(true), false);
  submission.finish(false);
  assert.equal(submission.begin(true), true);
  submission.finish(false);
  assert.equal(submission.begin(true), false);
});
