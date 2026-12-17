import { defineConfig } from "eslint/config"
import jsonSchemaPlugin from "eslint-plugin-json-schema-validator"
import { configs } from "eslint-plugin-yml"

import { fmRules } from "./formatting.js"

export const ymlRules = {
	// https://ota-meshi.github.io/eslint-plugin-yml/rules/#yaml-rules
	"yml/block-mapping-colon-indicator-newline"   : "warn",
	"yml/block-mapping-question-indicator-newline": "warn",
	"yml/block-mapping"                           : ["warn", { singleline: "never", multiline: "always" }],
	"yml/block-sequence-hyphen-indicator-newline" : "warn",
	"yml/block-sequence"                          : ["warn", { singleline: "never", multiline: "always" }],
	"yml/indent"                                  : "warn",
	"yml/no-trailing-zeros"                       : "warn",
	"yml/plain-scalar"                            : "warn",
	"yml/quotes"                                  : "warn",

	// https://ota-meshi.github.io/eslint-plugin-yml/rules/#extension-rules
	"yml/flow-mapping-curly-newline"   : fmRules["object-curly-newline"],
	"yml/flow-mapping-curly-spacing"   : fmRules["object-curly-spacing"],
	"yml/flow-sequence-bracket-newline": fmRules["array-bracket-newline"],
	"yml/flow-sequence-bracket-spacing": fmRules["array-bracket-spacing"],
	"yml/key-spacing"                  : fmRules["key-spacing"],
	"yml/no-multiple-empty-lines"      : fmRules["no-multiple-empty-lines"],
	"yml/spaced-comment"               : fmRules["spaced-comment"],
}

export const yaml = defineConfig([
	{
		files  : ["**/*.{yaml,yml}"],
		extends: [configs.recommended],
		plugins: { "json-schema-validator": jsonSchemaPlugin },
		rules  : ymlRules,
	},
])
