; Override for tree-sitter-vim 70521bc. The plugin query still targets the
; old dictionnary node and the pre-parenthesized_expression grammar.
; Remove this file once rainbow-delimiters.nvim updates its Vim query.

(list
  "[" @delimiter
  "]" @delimiter) @container

(dictionary
  "{" @delimiter
  (dictionary_entry
    ":" @delimiter)?
  "}" @delimiter) @container

(parenthesized_expression
  "(" @delimiter
  ")" @delimiter) @container
