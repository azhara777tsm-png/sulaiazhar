// Pure game rules only. Keep DOM and page rendering in app.js.
(function attachQuizLogic(root) {
  "use strict";

  function shuffle(items, random = Math.random) {
    if (!Array.isArray(items)) throw new TypeError("shuffle expects an array");
    const result = [...items];
    for (let index = result.length - 1; index > 0; index -= 1) {
      const raw = Number(random());
      const sample = Number.isFinite(raw) ? Math.min(0.999999999, Math.max(0, raw)) : 0;
      const swapIndex = Math.floor(sample * (index + 1));
      [result[index], result[swapIndex]] = [result[swapIndex], result[index]];
    }
    return result;
  }

  function prepareGame(questions, count = 8, random = Math.random) {
    if (!Array.isArray(questions)) throw new TypeError("questions must be an array");
    if (!Number.isInteger(count) || count < 1) throw new RangeError("count must be a positive integer");
    const valid = questions.filter(isValidQuestion);
    if (valid.length < count) throw new RangeError(`At least ${count} valid questions are required`);
    return shuffle(valid, random).slice(0, count).map(question => {
      const shuffledOptions = shuffle(
        question.options.map((text, index) => ({ text, index })),
        random
      );
      return {
        ...question,
        options: shuffledOptions.map(option => option.text),
        correct_index: shuffledOptions.findIndex(option => option.index === Number(question.correct_index))
      };
    });
  }

  function isValidQuestion(question) {
    return Boolean(
      question &&
      typeof question.prompt === "string" && question.prompt.trim() &&
      Array.isArray(question.options) && question.options.length === 4 &&
      question.options.every(option => typeof option === "string" && option.trim()) &&
      Number.isInteger(Number(question.correct_index)) &&
      Number(question.correct_index) >= 0 && Number(question.correct_index) < question.options.length
    );
  }

  function validateNickname(rawNickname) {
    const nickname = String(rawNickname ?? "").trim().replace(/\s+/g, " ");
    if (nickname.length < 2) return { valid: false, nickname, message: "Enter at least 2 characters." };
    if (nickname.length > 18) return { valid: false, nickname, message: "Keep your nickname under 18 characters." };
    if (!/^[\p{L}\p{N}_ -]+$/u.test(nickname)) {
      return { valid: false, nickname, message: "Use letters, numbers, spaces, _ or -." };
    }
    return { valid: true, nickname, message: "" };
  }

  function evaluateAnswer(question, selectedIndex, currentStreak) {
    if (!isValidQuestion(question)) throw new TypeError("A valid question is required");
    const correct = Number(selectedIndex) === Number(question.correct_index);
    const nextStreak = correct ? Math.max(0, Number(currentStreak) || 0) + 1 : 0;
    const bonus = correct && nextStreak % 3 === 0 ? 5 : 0;
    return {
      correct,
      streak: nextStreak,
      bonus,
      points: correct ? 10 + bonus : 0
    };
  }

  function accuracy(correctAnswers, totalQuestions) {
    if (!Number.isFinite(totalQuestions) || totalQuestions <= 0) return 0;
    return Math.round((Math.max(0, correctAnswers) / totalQuestions) * 100);
  }

  root.QuizLogic = Object.freeze({ shuffle, prepareGame, isValidQuestion, validateNickname, evaluateAnswer, accuracy });
})(window);
