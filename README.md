# setup

Use this package when a program sets up a machine: it says what differs from what you want (links, included files, clones, built programs, launch agents, preferences), and repairs it on request.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/setup", branch: "main")`
- `.product(name: "Setup", package: "setup")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

## Products

- `Setup` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Setup

- `Setup` (enum)
- `Setup.Agent` (struct)
- `Setup.Agent.Start` (enum)
- `Setup.Clone` (struct)
- `Setup.Difference` (struct)
- `Setup.Difference.Remedy` (enum)
- `Setup.Failure` (struct)
- `Setup.Include` (struct)
- `Setup.Link` (struct)
- `Setup.Machine` (struct)
- `Setup.Product` (struct)
- `Setup.Product.Age` (enum)
- `Setup.Report` (struct)
- `Setup.Step` (struct)
