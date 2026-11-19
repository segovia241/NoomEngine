// Genera la referencia del compilador Poryscript para comparar el port en GDScript.
// Uso (desde esta carpeta): GOFLAGS=-mod=mod go run . ../../../tests/data/pks_reference.json [archivos .pks extra...]
package main

import (
	"encoding/json"
	"fmt"
	"go/ast"
	"go/parser"
	"go/token"
	"os"
	"strings"

	"github.com/huderlem/poryscript/emitter"
	"github.com/huderlem/poryscript/lexer"
	pparser "github.com/huderlem/poryscript/parser"
)

// Repositorio de Poryscript, al lado de NoomEngine (../poryscript).
var repo = "../../../../poryscript/"

type result struct {
	Optimize bool   `json:"optimize"`
	Lines    bool   `json:"line_markers"`
	Out      string `json:"out"`
	Err      string `json:"err"`
}

type entry struct {
	Source  string   `json:"source"`
	Input   string   `json:"input"`
	Results []result `json:"results"`
}

func compile(input string, cc pparser.CommandConfig, opt, lm bool) (out string, errStr string) {
	defer func() {
		if r := recover(); r != nil {
			out = ""
			errStr = fmt.Sprintf("panic: %v", r)
		}
	}()
	switches := map[string]string{"GAME_VERSION": "RUBY", "LANG": "DE"}
	p := pparser.New(lexer.New(input), cc, repo+"font_config.json", "", 0, switches)
	prog, err := p.ParseProgram()
	if err != nil {
		return "", err.Error()
	}
	path := ""
	if lm {
		path = "corpus.pks"
	}
	e := emitter.New(prog, opt, lm, path)
	o, err := e.Emit()
	if err != nil {
		return "", err.Error()
	}
	return o, ""
}

func main() {
	var cc pparser.CommandConfig
	b, _ := os.ReadFile(repo + "command_config.json")
	json.Unmarshal(b, &cc)
	inputs := []entry{}
	seen := map[string]bool{}
	for _, f := range []string{"emitter/emitter_test.go", "parser/parser_test.go", "parser/formattext_test.go"} {
		fset := token.NewFileSet()
		file, err := parser.ParseFile(fset, repo+f, nil, 0)
		if err != nil {
			panic(err)
		}
		ast.Inspect(file, func(n ast.Node) bool {
			lit, ok := n.(*ast.BasicLit)
			if ok && lit.Kind == token.STRING && strings.HasPrefix(lit.Value, "`") {
				s := lit.Value[1 : len(lit.Value)-1]
				if len(strings.TrimSpace(s)) > 0 && !seen[s] {
					seen[s] = true
					inputs = append(inputs, entry{Source: fmt.Sprintf("%s:%d", f, fset.Position(lit.Pos()).Line), Input: s})
				}
			}
			return true
		})
	}
	for _, f := range os.Args[2:] {
		b, _ := os.ReadFile(f)
		inputs = append(inputs, entry{Source: f, Input: string(b)})
	}
	for i := range inputs {
		for _, cfg := range [][2]bool{{false, false}, {true, false}, {true, true}} {
			out, err := compile(inputs[i].Input, cc, cfg[0], cfg[1])
			inputs[i].Results = append(inputs[i].Results, result{cfg[0], cfg[1], out, err})
		}
	}
	data, _ := json.MarshalIndent(inputs, "", " ")
	os.WriteFile(os.Args[1], data, 0644)
	fmt.Println(len(inputs), "entradas")
}
