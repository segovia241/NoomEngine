const ts = require('typescript');
const fs = require('fs'), path = require('path');
const PS = '/home/noom/Documents/GitHub/pokemon-showdown';
const files = process.argv.slice(2).map(f => path.join(PS, f));
const counts = {};
for (const f of files) {
  const sf = ts.createSourceFile(f, fs.readFileSync(f, 'utf8'), ts.ScriptTarget.Latest, true);
  const visit = n => { const k = ts.SyntaxKind[n.kind]; counts[k] = (counts[k] || 0) + 1; ts.forEachChild(n, visit); };
  visit(sf);
}
const interesting = Object.entries(counts).filter(([k]) => !/Token|Keyword$|Identifier|Literal$|^SourceFile|EndOfFile|TypeReference|JSDoc/.test(k)).sort((a, b) => b[1] - a[1]);
console.log(interesting.map(([k, v]) => k + ':' + v).join('  '));
