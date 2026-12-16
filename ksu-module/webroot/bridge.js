export const runRootCommand = (cmd) => {
  return new Promise((resolve, reject) => {
    if (!window.ksu || typeof window.ksu.exec !== "function") {
      reject(new Error("KernelSU bridge unavailable"));
      return;
    }
    const callbackName = "ksu_cb_" + Math.random().toString(36).substring(2, 9);
    window[callbackName] = (errno, stdout, stderr) => {
      delete window[callbackName];
      if (errno === 0) {
        resolve(stdout || "");
      } else {
        reject(new Error(stderr || "Exit code " + errno));
      }
    };
    try {
      window.ksu.exec(cmd, "{}", callbackName);
    } catch (e) {
      delete window[callbackName];
      reject(e);
    }
  });
};
