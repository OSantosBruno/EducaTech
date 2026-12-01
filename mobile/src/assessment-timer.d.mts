export function assessmentSecondsRemaining(
  deadline: number,
  offset: number,
  now: number,
): number;

export interface AssessmentSubmission {
  readonly inFlight: boolean;
  readonly completed: boolean;
  begin(automatic: boolean): boolean;
  finish(succeeded: boolean): void;
}

export function createAssessmentSubmission(): AssessmentSubmission;
