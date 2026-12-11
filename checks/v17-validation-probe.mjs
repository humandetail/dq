// Isolated development transform: exports and traces the actual UI validators.
import { readFile, writeFile } from "node:fs/promises";
import ts from "typescript";
import { createServer } from "vite";
import { createChrome } from "/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs";

const input = JSON.parse(await readFile(process.argv[2], "utf8"));
const fixture = input.fixture;
const server = await createServer({ plugins: [{ name: "trace-save-validation", enforce: "pre",
  transform(source, id) {
    if (!id.endsWith("/src/m2.ts")) return;
    const parsed = ts.createSourceFile(id, source, ts.ScriptTarget.Latest, true, ts.ScriptKind.TS);
    const changes = [];
    function visit(node, name) {
      if (ts.isFunctionDeclaration(node)) name = node.name?.text;
      if (name?.startsWith("valid") && ts.isReturnStatement(node) && node.expression) {
        const parts = [];
        function split(expression) {
          if (ts.isBinaryExpression(expression) && expression.operatorToken.kind === ts.SyntaxKind.AmpersandAmpersandToken) {
            split(expression.left); split(expression.right);
          } else parts.push(expression);
        }
        split(node.expression);
        changes.push({ start: node.expression.getStart(parsed), end: node.expression.end,
          text: parts.map(part => `__probeValidation((${part.getText(parsed)}),${JSON.stringify(name + ":" +
            (parsed.getLineAndCharacterOfPosition(part.getStart(parsed)).line + 1) + " " + part.getText(parsed).slice(0, 160))})`).join(" && ") });
        return;
      }
      ts.forEachChild(node, child => visit(child, name));
    }
    visit(parsed);
    for (const change of changes.sort((a, b) => b.start - a.start))
      source = source.slice(0, change.start) + change.text + source.slice(change.end);
    return { code: `function __probeValidation(value,where){if(!value)(globalThis.__validationFailures??=[]).push(where);return value;}\n` +
      source + "\nexport {validRun,validProfile};", map: null };
  } }], server: { host: "127.0.0.1", port: 0, watch: null } });
await server.listen();
const browser = createChrome({ prefix: "td3-validation-" });
const ws = new WebSocket(await browser.launch());
await new Promise(resolve => ws.addEventListener("open", resolve, { once: true }));
let serial = 0;
const requests = new Map();
ws.addEventListener("message", event => {
  const message = JSON.parse(event.data), request = requests.get(message.id);
  if (request) { requests.delete(message.id); message.error ? request.reject(Error(message.error.message)) : request.resolve(message.result); }
});
function send(method, params = {}, sessionId) {
  return new Promise((resolve, reject) => { const id = ++serial; requests.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params, sessionId })); });
}
try {
  const { targetId } = await send("Target.createTarget", { url: "about:blank" });
  const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
  const base = server.resolvedUrls.local[0];
  await send("Page.enable", {}, sessionId);
  const loaded = new Promise(resolve => {
    const listener = event => { const message = JSON.parse(event.data);
      if (message.method === "Page.loadEventFired" && message.sessionId === sessionId) {
        ws.removeEventListener("message", listener); resolve();
      }
    }; ws.addEventListener("message", listener);
  });
  await send("Page.navigate", { url: base + "m2.html" }, sessionId); await loaded;
  const result = await send("Runtime.evaluate", { awaitPromise: true, returnByValue: true,
    expression: `(async()=>{const {validRun,validProfile}=await import('/src/m2.ts');globalThis.__validationFailures=[];
      const run=${JSON.stringify(fixture)};const profile=${JSON.stringify(input.profile ?? {score:0,claims:[]})};
      const valid=validRun(run),profileValid=validProfile(profile);
      return {valid,profileValid,failures:globalThis.__validationFailures};})()` }, sessionId);
  if (result.exceptionDetails) throw Error(JSON.stringify(result.exceptionDetails));
  const output = JSON.stringify(result.result.value, null, 2) + "\n";
  await writeFile(process.argv[3], output); console.log(output);
} finally { await browser.stop(ws); await server.close(); }
