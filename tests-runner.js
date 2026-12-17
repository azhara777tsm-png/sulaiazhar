(() => {
  "use strict";

  const question = window.QuizQuestionBank[0];
  const cases = [
    ["Shuffle returns a new array without mutating the deck", () => {
      const original = [1, 2, 3, 4];
      const result = QuizLogic.shuffle(original, () => 0);
      return result !== original && original.join(",") === "1,2,3,4" && [...result].sort().join(",") === "1,2,3,4";
    }],
    ["Fisher–Yates changes order when the random source requests swaps", () => {
      return QuizLogic.shuffle(["a", "b", "c", "d"], () => 0).join("") === "bcda";
    }],
    ["A round contains eight different valid questions", () => {
      const round = QuizLogic.prepareGame(window.QuizQuestionBank, 8, () => 0.43);
      return round.length === 8 && new Set(round.map(item => item.id)).size === 8 && round.every(QuizLogic.isValidQuestion);
    }],
    ["A correct answer starts at ten points", () => {
      const result = QuizLogic.evaluateAnswer(question, question.correct_index, 0);
      return result.correct && result.points === 10 && result.streak === 1 && result.bonus === 0;
    }],
    ["The third correct answer in a row adds five bonus points", () => {
      const result = QuizLogic.evaluateAnswer(question, question.correct_index, 2);
      return result.correct && result.points === 15 && result.streak === 3 && result.bonus === 5;
    }],
    ["A wrong answer gives zero points and resets the streak", () => {
      const result = QuizLogic.evaluateAnswer(question, (question.correct_index + 1) % 4, 2);
      return !result.correct && result.points === 0 && result.streak === 0;
    }],
    ["Nickname validation accepts Azhar and rejects blank input", () => {
      return QuizLogic.validateNickname("Azhar").valid && !QuizLogic.validateNickname(" ").valid;
    }],
    ["Accuracy handles a round and a zero-question edge case", () => {
      return QuizLogic.accuracy(4, 8) === 50 && QuizLogic.accuracy(0, 0) === 0;
    }]
  ];

  const list = document.getElementById("test-list");
  const summary = document.getElementById("test-summary");
  const count = document.getElementById("test-count");

  function runTests() {
    list.replaceChildren();
    let passed = 0;
    cases.forEach(([name, run], index) => {
      let success = false;
      try { success = Boolean(run()); } catch (error) { console.error(name, error); }
      if (success) passed += 1;
      const row = document.createElement("li");
      row.dataset.result = success ? "pass" : "fail";
      row.style.setProperty("--delay", `${index * 45}ms`);
      const number = document.createElement("span");
      number.className = "test-number";
      number.textContent = String(index + 1).padStart(2, "0");
      const label = document.createElement("span");
      label.textContent = name;
      const result = document.createElement("strong");
      result.className = "test-result";
      result.textContent = success ? "PASS" : "FAIL";
      row.append(number, label, result);
      list.append(row);
    });
    count.textContent = `${cases.length} CASES`;
    summary.dataset.state = passed === cases.length ? "success" : "error";
    summary.querySelector("span:last-child").textContent = `${passed}/${cases.length} self-tests passed${passed === cases.length ? ". All rules are ready." : ". Review the failing cases."}`;
    summary.querySelector(".notice-mark").textContent = passed === cases.length ? "✓" : "!";
  }

  document.getElementById("run-tests").addEventListener("click", runTests);
  runTests();
})();
