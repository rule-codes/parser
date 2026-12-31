# parser

Use this package to read typed values from an input by composing parsers.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/parser", branch: "main")`
- `.product(name: "Parser", package: "parser")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Parser` (library)

## Traits

- `Tagged`
- `Repetition`
- `Append`
- `Either`
- `Pair`
- `Skip`
- `Always`
- `Lazy`
- `Map`
- `Optic`
- `Predicate`
- `Search`
- `Iterator`
- `Collection`
- `CollectionLeaves`
- `IteratorLeaves`
- `Product`
- `Choice`
- `Machine`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Parser

- `Always.Parser` (struct)
- `Always.Parser.Failure` (typealias)
- `Always.Parser.Output` (typealias)
- `Append.AppendFailure` (typealias)
- `Append.Parser` (struct)
- `Append.Parser.Input` (typealias)
- `Array.Parser` (struct)
- `Array.Parser.Error` (typealias)
- `Array.Parser.Failure` (typealias)
- `Array.Parser.Output` (typealias)
- `ArraySlice.Parser` (struct)
- `ArraySlice.Parser.Error` (typealias)
- `ArraySlice.Parser.Failure` (typealias)
- `ArraySlice.Parser.Output` (typealias)
- `Character.Parser` (struct)
- `Character.Parser.Error` (typealias)
- `Character.Parser.Failure` (typealias)
- `Character.Parser.Input` (typealias)
- `Character.Parser.Output` (typealias)
- `Either.Parser` (struct)
- `Either.Parser.Failure` (typealias)
- `Either.Parser.Input` (typealias)
- `Either.Parser.Output` (typealias)
- `Lazy.Parser` (struct)
- `Lazy.Parser.Input` (typealias)
- `Lazy.Parser.Output` (typealias)
- `Map.Error.Parser` (struct)
- `Map.Error.Parser.Input` (typealias)
- `Map.Error.Parser.Output` (typealias)
- `Map.Flat` (enum)
- `Map.Flat.Parser` (struct)
- `Map.Flat.Parser.Input` (typealias)
- `Map.Flat.Parser.Output` (typealias)
- `Map.Parser` (struct)
- `Map.Parser.Input` (typealias)
- `Map.Parser.Output` (typealias)
- `Optional.Parser` (struct)
- `Optional.Parser.Failure` (typealias)
- `Optional.Parser.Input` (typealias)
- `Optional.Parser.Output` (typealias)
- `Pair.Parser` (struct)
- `Pair.Parser.Input` (typealias)
- `Pair.Parser.Output` (typealias)
- `Parser` (enum)
- `Parser.Backtracking` (struct)
- `Parser.Backtracking.Failure` (typealias)
- `Parser.Backtracking.Input` (typealias)
- `Parser.Backtracking.Output` (typealias)
- `Parser.Between` (struct)
- `Parser.Between.Failure` (typealias)
- `Parser.Between.Input` (typealias)
- `Parser.Between.Output` (typealias)
- `Parser.Builder` (enum)
- `Parser.Chain` (enum)
- `Parser.Chain.Access` (struct)
- `Parser.Chain.Left` (struct)
- `Parser.Chain.Left.Failure` (typealias)
- `Parser.Chain.Left.Input` (typealias)
- `Parser.Chain.Left.Output` (typealias)
- `Parser.Chain.Right` (struct)
- `Parser.Chain.Right.Failure` (typealias)
- `Parser.Chain.Right.Input` (typealias)
- `Parser.Chain.Right.Output` (typealias)
- `Parser.Choice` (enum)
- `Parser.Choice.Two` (struct)
- `Parser.Choice.Two.Error` (enum)
- `Parser.Choice.Two.Failure` (typealias)
- `Parser.Choice.Two.Input` (typealias)
- `Parser.Choice.Two.Output` (typealias)
- `Parser.Condition` (enum)
- `Parser.Condition.Error` (enum)
- `Parser.Constraint` (enum)
- `Parser.Constraint.Error` (enum)
- `Parser.Consumed` (struct)
- `Parser.Consumed.Failure` (typealias)
- `Parser.Consumed.Input` (typealias)
- `Parser.Consumed.Output` (typealias)
- `Parser.End` (struct)
- `Parser.End.Error` (enum)
- `Parser.End.Failure` (typealias)
- `Parser.End.Output` (typealias)
- `Parser.Expression` (enum)
- `Parser.Expression.Associativity` (enum)
- `Parser.Expression.Climbing` (struct)
- `Parser.Expression.Climbing.Failure` (typealias)
- `Parser.Expression.Climbing.Input` (typealias)
- `Parser.Expression.Climbing.Operand` (typealias)
- `Parser.Expression.Climbing.Output` (typealias)
- `Parser.Expression.Operator` (struct)
- `Parser.Expression.Postfix` (struct)
- `Parser.Expression.Prefix` (struct)
- `Parser.Expression.Ternary` (struct)
- `Parser.First` (enum)
- `Parser.First.Element` (struct)
- `Parser.First.Element.Failure` (typealias)
- `Parser.First.Element.Input` (typealias)
- `Parser.First.Element.Output` (typealias)
- `Parser.First.Error` (enum)
- `Parser.First.Where` (struct)
- `Parser.First.Where.Error` (enum)
- `Parser.First.Where.Failure` (typealias)
- `Parser.First.Where.Input` (typealias)
- `Parser.First.Where.Output` (typealias)
- `Parser.Literal` (struct)
- `Parser.Literal.Error` (enum)
- `Parser.Literal.Failure` (typealias)
- `Parser.Literal.Output` (typealias)
- `Parser.Machine` (enum)
- `Parser.Machine.Builder` (struct)
- `Parser.Machine.Compiled` (struct)
- `Parser.Machine.Compiled.Failure` (typealias)
- `Parser.Machine.Compiled.Input` (typealias)
- `Parser.Machine.Compiled.Output` (typealias)
- `Parser.Machine.Edit` (struct)
- `Parser.Machine.Expression` (struct)
- `Parser.Machine.Incremental` (struct)
- `Parser.Machine.Leaf` (struct)
- `Parser.Machine.Lookahead` (enum)
- `Parser.Machine.Node` (typealias)
- `Parser.Machine.Prepared` (struct)
- `Parser.Machine.Program` (typealias)
- `Parser.Machine.Reference` (struct)
- `Parser.Machine.Witness` (struct)
- `Parser.Many` (struct)
- `Parser.Many.Error` (enum)
- `Parser.Many.Failure` (typealias)
- `Parser.Many.Input` (typealias)
- `Parser.Many.Output` (typealias)
- `Parser.Many.Separated` (struct)
- `Parser.Many.Separated.Error` (enum)
- `Parser.Many.Separated.Failure` (typealias)
- `Parser.Many.Separated.Input` (typealias)
- `Parser.Many.Separated.Output` (typealias)
- `Parser.Match` (enum)
- `Parser.Match.Error` (enum)
- `Parser.Not` (struct)
- `Parser.Not.Error` (enum)
- `Parser.Not.Failure` (typealias)
- `Parser.Not.Input` (typealias)
- `Parser.Not.Output` (typealias)
- `Parser.Optionally` (struct)
- `Parser.Optionally.Failure` (typealias)
- `Parser.Optionally.Input` (typealias)
- `Parser.Optionally.Output` (typealias)
- `Parser.Peek` (struct)
- `Parser.Peek.Failure` (typealias)
- `Parser.Peek.Input` (typealias)
- `Parser.Peek.Output` (typealias)
- `Parser.Prefix` (enum)
- `Parser.Prefix.Before` (struct)
- `Parser.Prefix.Before.Failure` (typealias)
- `Parser.Prefix.Before.Output` (typealias)
- `Parser.Prefix.Through` (struct)
- `Parser.Prefix.Through.Error` (enum)
- `Parser.Prefix.Through.Failure` (typealias)
- `Parser.Prefix.Through.Output` (typealias)
- `Parser.Prefix.While` (struct)
- `Parser.Prefix.While.Error` (enum)
- `Parser.Prefix.While.Failure` (typealias)
- `Parser.Prefix.While.Output` (typealias)
- `Parser.Rest` (struct)
- `Parser.Rest.Failure` (typealias)
- `Parser.Rest.Output` (typealias)
- `Parser.Separated` (struct)
- `Parser.Separated.Failure` (typealias)
- `Parser.Separated.Input` (typealias)
- `Parser.Separated.Output` (typealias)
- `Parser.Separated.Trailing` (enum)
- `Parser.Within` (struct)
- `Parser.Within.Error` (enum)
- `Parser.Within.Failure` (typealias)
- `Parser.Within.Input` (typealias)
- `Parser.Within.Output` (typealias)
- `Parser.Witness` (struct)
- `Parsing` (protocol)
- `Predicate.Parser` (struct)
- `Predicate.Parser.Error` (typealias)
- `Predicate.Parser.Failure` (typealias)
- `Predicate.Parser.Output` (typealias)
- `Repetition.Parser` (struct)
- `Repetition.Parser.Failure` (typealias)
- `Repetition.Parser.Input` (typealias)
- `Repetition.Parser.Output` (typealias)
- `Result.Parser` (struct)
- `Search.Selection.Parser` (struct)
- `Search.Selection.Parser.Failure` (typealias)
- `Search.Selection.Parser.Output` (typealias)
- `Skip.Parser` (struct)
- `Skip.Parser.Input` (typealias)
- `Skip.Parser.Output` (typealias)
- `Slice.Parser` (struct)
- `Slice.Parser.Error` (enum)
- `Slice.Parser.Failure` (typealias)
- `Slice.Parser.Output` (typealias)
- `String.Parser` (struct)
- `String.Parser.Error` (typealias)
- `String.Parser.Failure` (typealias)
- `String.Parser.Input` (typealias)
- `String.Parser.Output` (typealias)
- `Substring.Parser` (struct)
- `Substring.Parser.Error` (typealias)
- `Substring.Parser.Failure` (typealias)
- `Substring.Parser.Input` (typealias)
- `Substring.Parser.Output` (typealias)
- `Tagged.Parser` (struct)
