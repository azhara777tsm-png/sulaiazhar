(() => {
  "use strict";

  const $ = id => document.getElementById(id);
  const localQuestions = Array.isArray(window.QuizQuestionBank) ? window.QuizQuestionBank : [];
  const state = {
    questions: [...localQuestions],
    scores: [],
    db: null,
    source: "local",
    player: "",
    round: [],
    index: 0,
    score: 0,
    streak: 0,
    bestStreak: 0,
    correctAnswers: 0,
    seconds: 20,
    timerId: null,
    answered: false
  };

  const dom = {
    appNotice: $("app-notice"), noticeText: $("app-notice-text"), connectionPill: $("connection-pill"),
    databaseTitle: $("database-title"), databaseCopy: $("database-copy"), leaderSource: $("leader-source"),
    leaderboard: $("leaderboard"), startPanel: $("start-panel"), startForm: $("start-form"), nickname: $("nickname"),
    nicknameError: $("nickname-error"), gamePanel: $("game-panel"), gamePlayer: $("game-player"), timerWrap: $("timer-wrap"),
    timer: $("timer"), questionCount: $("question-count"), scoreDisplay: $("score-display"), progress: $("progress-fill"),
    progressTrack: document.querySelector(".progress-track"), questionTopic: $("question-topic"), questionText: $("question-text"),
    answerGrid: $("answer-grid"), feedback: $("answer-feedback"), streakDisplay: $("streak-display"), nextButton: $("next-button"),
    resultPanel: $("result-panel"), resultTitle: $("result-title"), resultCopy: $("result-copy"), finalScore: $("final-score"),
    finalStreak: $("final-streak"), finalAccuracy: $("final-accuracy"), playAgain: $("play-again"), changePlayer: $("change-player")
  };

  function setNotice(kind, message) {
    dom.appNotice.dataset.state = kind;
    dom.noticeText.textContent = message;
  }

  function setConnection(label, kind = "ready") {
    dom.connectionPill.dataset.state = kind;
    dom.connectionPill.innerHTML = "<i></i> ";
    dom.connectionPill.append(document.createTextNode(label));
  }

  function getLocalScores() {
    try {
      const saved = JSON.parse(localStorage.getItem("quiz-arena-scoreboard-v1") || "[]");
      return Array.isArray(saved) ? saved.filter(item => item && typeof item.nickname === "string" && Number.isFinite(Number(item.score))) : [];
    } catch (error) {
      console.warn("Local scores are unavailable.", error);
      return [];
    }
  }

  function sortScores(scores) {
    return [...scores].sort((a, b) => Number(b.score) - Number(a.score) || new Date(a.created_at || 0) - new Date(b.created_at || 0)).slice(0, 10);
  }

  function renderLeaderboard(scores = state.scores) {
    dom.leaderboard.replaceChildren();
    const topScores = sortScores(scores);
    if (!topScores.length) {
      const empty = document.createElement("li");
      empty.className = "leader-empty";
      empty.textContent = "No paws on the board yet — be first.";
      dom.leaderboard.append(empty);
      return;
    }

    topScores.forEach((entry, index) => {
      const row = document.createElement("li");
      row.style.setProperty("--delay", `${index * 38}ms`);
      const rank = document.createElement("span");
      rank.className = "leader-rank";
      rank.textContent = String(index + 1).padStart(2, "0");
      const nickname = document.createElement("span");
      nickname.className = "leader-name";
      nickname.textContent = entry.nickname;
      const score = document.createElement("strong");
      score.className = "leader-score";
      score.textContent = String(Number(entry.score)).padStart(3, "0");
      row.append(rank, nickname, score);
      dom.leaderboard.append(row);
    });
  }

  async function loadLeaderboard() {
    if (state.db) {
      const { data, error } = await state.db.from("scores")
        .select("nickname,score,best_streak,created_at")
        .order("score", { ascending: false })
        .order("created_at", { ascending: true })
        .limit(10);
      if (error) throw error;
      state.scores = data || [];
      dom.leaderSource.textContent = "SUPABASE / CLOUD SCORES";
    } else {
      state.scores = sortScores(getLocalScores());
      dom.leaderSource.textContent = "THIS BROWSER / LOCAL";
    }
    renderLeaderboard();
  }

  async function initialize() {
    setNotice("loading", "Loading question deck and leaderboard…");
    const config = window.QUIZ_CONFIG || {};
    const configured = config.supabaseUrl && config.supabaseAnonKey && window.supabase?.createClient;

    if (!configured) {
      state.source = "local";
      state.scores = sortScores(getLocalScores());
      setConnection("DEMO MODE", "demo");
      dom.databaseTitle.textContent = "DEMO DATABASE / LOCAL";
      dom.databaseCopy.textContent = "The 64-word cat-themed deck is ready. Scores stay in this browser until Supabase is connected.";
      dom.leaderSource.textContent = "THIS BROWSER / LOCAL";
      renderLeaderboard();
      setNotice("success", "The 64-word den is open. Add the Supabase URL and public anon key in config.js to turn on cloud scores.");
      return;
    }

    try {
      state.db = window.supabase.createClient(config.supabaseUrl, config.supabaseAnonKey);
      const { data, error } = await state.db.from("questions")
        .select("id,prompt,options,correct_index,explanation")
        .eq("active", true);
      if (error) throw error;
      const validQuestions = (data || []).filter(QuizLogic.isValidQuestion);
      if (validQuestions.length < 8) throw new Error("The database needs at least 8 active, valid questions.");
      state.questions = validQuestions;
      state.source = "supabase";
      setConnection("SUPABASE LIVE", "live");
      dom.databaseTitle.textContent = "SUPABASE / CONNECTED";
      dom.databaseCopy.textContent = `${validQuestions.length} vocabulary words and top scores load from the project database.`;
      setNotice("success", `Supabase is connected. Eight words are shuffled from the ${validQuestions.length}-word deck for each new game.`);
      await loadLeaderboard();
    } catch (error) {
      console.error("Supabase setup failed; using the local deck.", error);
      state.db = null;
      state.source = "local";
      state.questions = [...localQuestions];
      state.scores = sortScores(getLocalScores());
      setConnection("LOCAL FALLBACK", "error");
      dom.databaseTitle.textContent = "LOCAL FALLBACK / OFFLINE";
      dom.databaseCopy.textContent = "Cloud data could not be reached. The 64-word cat deck still works, and new scores save locally.";
      dom.leaderSource.textContent = "THIS BROWSER / LOCAL";
      renderLeaderboard();
      setNotice("error", `Could not load Supabase data: ${error.message || "connection error"}. Using the built-in question deck.`);
    }
  }

  function stopTimer() {
    if (state.timerId !== null) window.clearInterval(state.timerId);
    state.timerId = null;
  }

  function updateTimer() {
    dom.timer.textContent = String(state.seconds).padStart(2, "0");
    dom.timerWrap.classList.toggle("is-low", state.seconds <= 5);
    dom.timerWrap.setAttribute("aria-label", `${state.seconds} seconds remaining`);
  }

  function startTimer() {
    stopTimer();
    state.seconds = 20;
    updateTimer();
    state.timerId = window.setInterval(() => {
      state.seconds -= 1;
      updateTimer();
      if (state.seconds <= 0) resolveAnswer(-1, true);
    }, 1000);
  }

  function startGame(playerName) {
    stopTimer();
    state.player = playerName;
    state.round = QuizLogic.prepareGame(state.questions, 8);
    state.index = 0;
    state.score = 0;
    state.streak = 0;
    state.bestStreak = 0;
    state.correctAnswers = 0;
    state.answered = false;
    dom.gamePlayer.textContent = `PLAYER / ${state.player.toUpperCase()}`;
    dom.startPanel.hidden = true;
    dom.resultPanel.hidden = true;
    dom.gamePanel.hidden = false;
    renderQuestion();
  }

  function renderQuestion() {
    const question = state.round[state.index];
    state.answered = false;
    dom.feedback.hidden = true;
    dom.feedback.removeAttribute("data-correct");
    dom.nextButton.hidden = true;
    dom.questionCount.textContent = `QUESTION ${String(state.index + 1).padStart(2, "0")} / 08`;
    dom.scoreDisplay.textContent = `SCORE ${String(state.score).padStart(3, "0")}`;
    dom.questionTopic.textContent = `MEOW VOCAB / ${String(state.index + 1).padStart(2, "0")}`;
    dom.questionText.textContent = question.prompt;
    dom.progress.style.width = `${(state.index / 8) * 100}%`;
    dom.progressTrack.setAttribute("aria-valuenow", String(state.index));
    dom.streakDisplay.textContent = `STREAK ${String(state.streak).padStart(2, "0")}`;
    dom.answerGrid.replaceChildren();

    question.options.forEach((option, index) => {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "answer-button";
      button.dataset.index = String(index);
      const optionIndex = document.createElement("span");
      optionIndex.className = "answer-index";
      optionIndex.textContent = String.fromCharCode(65 + index);
      const text = document.createElement("span");
      text.className = "answer-copy";
      text.textContent = option;
      button.append(optionIndex, text);
      button.addEventListener("click", () => resolveAnswer(index, false));
      dom.answerGrid.append(button);
    });
    startTimer();
  }

  function resolveAnswer(selectedIndex, timedOut) {
    if (state.answered) return;
    state.answered = true;
    stopTimer();
    const question = state.round[state.index];
    const result = timedOut
      ? { correct: false, streak: 0, bonus: 0, points: 0 }
      : QuizLogic.evaluateAnswer(question, selectedIndex, state.streak);
    state.streak = result.streak;
    state.bestStreak = Math.max(state.bestStreak, state.streak);
    state.score += result.points;
    if (result.correct) state.correctAnswers += 1;

    dom.answerGrid.querySelectorAll(".answer-button").forEach(button => {
      const index = Number(button.dataset.index);
      button.disabled = true;
      if (index === Number(question.correct_index)) button.classList.add("is-correct");
      if (!timedOut && index === selectedIndex && !result.correct) button.classList.add("is-wrong");
    });
    const lead = timedOut ? "TIME'S UP." : result.correct ? `CORRECT · +${result.points} POINTS${result.bonus ? " · +5 STREAK BONUS" : ""}.` : "NOT QUITE · 0 POINTS.";
    dom.feedback.textContent = `${lead} ${question.explanation || "Review the word and keep going."}`;
    dom.feedback.dataset.correct = String(result.correct);
    dom.feedback.hidden = false;
    dom.scoreDisplay.textContent = `SCORE ${String(state.score).padStart(3, "0")}`;
    dom.streakDisplay.textContent = `STREAK ${String(state.streak).padStart(2, "0")}`;
    dom.progress.style.width = `${((state.index + 1) / 8) * 100}%`;
    dom.progressTrack.setAttribute("aria-valuenow", String(state.index + 1));
    dom.nextButton.textContent = state.index === 7 ? "See results →" : "Continue →";
    dom.nextButton.hidden = false;
  }

  async function saveScore() {
    const record = {
      nickname: state.player,
      score: state.score,
      best_streak: state.bestStreak,
      created_at: new Date().toISOString()
    };

    if (state.db) {
      try {
        const { error } = await state.db.from("scores").insert({
          nickname: record.nickname,
          score: record.score,
          best_streak: record.best_streak,
          questions_total: 8,
          topic: "english-vocabulary"
        });
        if (error) throw error;
        await loadLeaderboard();
        setNotice("success", `Score saved to the cloud for ${state.player}. Nice run.`);
        return;
      } catch (error) {
        console.error("Could not save the score to Supabase.", error);
        setNotice("error", "Cloud save failed. The score is saved in this browser instead.");
      }
    }

    try {
      const saved = getLocalScores();
      saved.push(record);
      localStorage.setItem("quiz-arena-scoreboard-v1", JSON.stringify(sortScores(saved)));
      state.scores = sortScores(saved);
      renderLeaderboard();
    } catch (error) {
      console.error("Could not save the score locally.", error);
      setNotice("error", "The score is shown here, but this browser could not save it.");
      return;
    }
    if (!state.db) setNotice("success", `Round complete. Score saved on this device for ${state.player}.`);
  }

  function finishGame() {
    stopTimer();
    dom.gamePanel.hidden = true;
    dom.resultPanel.hidden = false;
    dom.resultTitle.textContent = state.score >= 70 ? "Top cat!" : state.score >= 40 ? "Good paws!" : "First purr.";
    dom.resultCopy.textContent = `${state.player}, your eight words were shuffled from the 64-word den. Play again to meet a new mix of curious cat words and everyday English.`;
    dom.finalScore.textContent = String(state.score).padStart(3, "0");
    dom.finalStreak.textContent = String(state.bestStreak).padStart(2, "0");
    dom.finalAccuracy.textContent = `${QuizLogic.accuracy(state.correctAnswers, 8)}%`;
    void saveScore();
    dom.resultPanel.scrollIntoView({ behavior: "smooth", block: "center" });
  }

  dom.startForm.addEventListener("submit", event => {
    event.preventDefault();
    const result = QuizLogic.validateNickname(dom.nickname.value);
    if (!result.valid) {
      dom.nicknameError.textContent = result.message;
      dom.nickname.setAttribute("aria-invalid", "true");
      dom.nickname.focus();
      return;
    }
    dom.nicknameError.textContent = "";
    dom.nickname.removeAttribute("aria-invalid");
    try {
      startGame(result.nickname);
    } catch (error) {
      console.error("Could not start a quiz round.", error);
      setNotice("error", "The question deck is incomplete. Reload the page or check the database question table.");
    }
  });

  dom.nickname.addEventListener("input", () => {
    dom.nicknameError.textContent = "";
    dom.nickname.removeAttribute("aria-invalid");
  });

  dom.nextButton.addEventListener("click", () => {
    if (!state.answered) return;
    if (state.index >= 7) {
      finishGame();
      return;
    }
    state.index += 1;
    renderQuestion();
  });

  dom.playAgain.addEventListener("click", () => startGame(state.player));
  dom.changePlayer.addEventListener("click", () => {
    dom.resultPanel.hidden = true;
    dom.startPanel.hidden = false;
    dom.nickname.value = "";
    dom.nickname.focus();
  });

  void initialize();
})();
