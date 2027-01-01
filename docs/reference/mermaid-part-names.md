# Names of the parts of a Mermaid diagram

[A diagram from Mermaid](diagram-element.md#a-diagram-from-mermaid) gives the names for a
flowchart, a swimlane diagram and an agent flow. Each other type names its parts as
follows.

## Sequence diagram

A message is an edge from one actor to the other. Thus a message without its own part
shows from the step where both of its actors show:

| Element of a sequence diagram | Name | Example |
| --- | --- | --- |
| An actor or a participant, with its lifeline and its activations | Its id | `Web` for `participant Web as Web app` |
| A message | The two actors and the arrow: `<->` for a message with a head at each end, else `->` | `Customer->Web` |
| A second message between the same actors in the same direction | The name of the first message, then `:2` | `Web->Customer:2` |
| A note | `note` and its number, in the order of the source | `note1` |

## Class diagram

A class diagram names a relation by its two classes and its arrow. The arrow points to the
end with a marker, such as the triangle of `<|--`:

| Element of a class diagram | Name | Example |
| --- | --- | --- |
| A class | Its id | `Turtle` |
| A namespace | Its id. Each class in it has the namespace as its parent. | `Reef` |
| A relation | The two classes, in the order of the source, and the arrow. The arrow is `->` for a marker at the second class, and `<-` for a marker at the first class. It is `<->` for a marker at each end, and `--` for no marker. | `Animal<-Turtle` for `Animal <\|-- Turtle` |
| A second relation between the same classes in the same direction | The name of the first relation, then `:2` | `Animal<-Turtle:2` |
| A note | `note` and its number from 0, in the order of the source | `note0` |
| The line from a note to its class | The note, `--` and the class | `note0--Turtle` |

## State diagram

A state diagram names a transition by its two states. A composite state is a container:

| Element of a state diagram | Name | Example |
| --- | --- | --- |
| A state | Its id | `Draft` |
| A composite state | Its id. Each state in it, and in each of its concurrent regions, has it as its parent. | `Review` |
| The start and the end of the diagram | `root_start` and `root_end` | `root_start` |
| The start and the end in a composite state | The composite state, then `_start` or `_end` | `Review_start` |
| A transition | The two states and `->` | `Draft->Submitted` |
| A second transition between the same states in the same direction | The name of the first transition, then `:2` | `Draft->Submitted:2` |
| A note | `note` and its number, in the order of the source | `note1` |
| The line from a note to its state | The note, `--` and the state | `note1--Draft` |

## Entity relationship diagram

An entity relationship diagram names a relationship by its two entities. A relationship has
no direction, so its arrow is `--`:

| Element of an entity relationship diagram | Name | Example |
| --- | --- | --- |
| An entity | Its name in the source | `CUSTOMER` |
| A relationship | The two entities, in the order of the source, and `--` | `CUSTOMER--ORDER` |
| A second relationship between the same entities | The name of the first relationship, then `:2` | `CUSTOMER--ORDER:2` |

## C4 diagram

A C4 diagram names a relationship by its two ends. A boundary is a container:

| Element of a C4 diagram | Name | Example |
| --- | --- | --- |
| A person, a system, a container or a component | Its alias | `web` for `System(web, "Web store")` |
| A boundary or a deployment node | Its alias. Each shape in it has it as its parent. | `shop` |
| A relationship | The two ends and the arrow: `<-` for `Rel_Back`, `<->` for `BiRel`, else `->` | `customer->web` |

Mermaid keeps one relationship for two ends in the same order, so the last relationship of
the source replaces the others.

## Architecture diagram

An architecture diagram names an edge by its two ends. A group is a container:

| Element of an architecture diagram | Name | Example |
| --- | --- | --- |
| A service or a junction | Its id | `api` |
| A group | Its id. Each service, junction or group in it has it as its parent. | `cloud` |
| An edge | The two ends and the arrow. The arrow is `->` for a head at the second end, and `<-` for a head at the first end. It is `<->` for a head at each end, and `--` for no head. | `web->api` for `web:R --> L:api` |
| A second edge between the same ends with the same arrow | The name of the first edge, then `:2` | `web->api:2` |

## Block diagram

A block diagram names an edge by its two ends. A composite block is a container:

| Element of a block diagram | Name | Example |
| --- | --- | --- |
| A block | Its id | `server` |
| A composite block | Its id. Each block in it has it as its parent. | `store` for `block:store` |
| An edge | The two ends and the arrow. The arrow is `->` for a head at the end, and `<-` for a head at the start. It is `<->` for a head at each end, and `--` for no head. | `server->db` |
| A second edge between the same ends with the same arrow | The name of the first edge, then `:2` | `server->db:2` |

## Mindmap

A mindmap names each line by the node and its child. A line has no direction, so its arrow
is `--`:

| Element of a mindmap | Name | Example |
| --- | --- | --- |
| A node | Its id, or its text for a node without an id | `root` for `root((Expresso))`, `Code` for `Code` |
| The line from a node to a child | The node, `--` and the child | `root--Elements` |

## Requirement diagram

A requirement diagram names a relationship by its source and its destination:

| Element of a requirement diagram | Name | Example |
| --- | --- | --- |
| A requirement or an element | Its name | `fast` |
| A relationship | The source, `->` and the destination. The type of the relationship is its label. | `bundle->fast` for `bundle - satisfies -> fast` and for `fast <- satisfies - bundle` |
| A second relationship between the same ends in the same direction | The name of the first relationship, then `:2` | `bundle->fast:2` |

## Use case diagram

A use case diagram names a relationship by its two ends. A system boundary is a container:

| Element of a use case diagram | Name | Example |
| --- | --- | --- |
| An actor or a use case | Its id | `Talk` for `Talk("Give the talk")` |
| A system boundary | Its id. Each use case in it has it as its parent. | `Expresso` |
| A relationship | The two ends and the arrow: `->` for `-->`, `<-` for `<--`, and `--` for `---` and `--` | `Presenter->Talk` |
| A second relationship between the same ends with the same arrow | The name of the first relationship, then `:2` | `Presenter->Talk:2` |

## Git graph

A git graph names each line by the parent commit and the commit. A line has no head, so its
arrow is `--`:

| Element of a git graph | Name | Example |
| --- | --- | --- |
| A branch, with its lane and its label | Its name. Each commit on it has it as its parent. | `feature` |
| A commit | Its id, or the id of Mermaid for a commit without an `id` | `deck` for `commit id: "deck"` |
| The line from a parent to a commit | The parent, `--` and the commit | `deck--chart` |

Give each commit an `id`. Mermaid makes a random id for a commit without one, so a part
cannot name that commit.

## Gantt chart

A Gantt chart draws no line between two tasks, so each task is a node with no edges:

| Element of a Gantt chart | Name | Example |
| --- | --- | --- |
| A task or a milestone | Its id, or the id of Mermaid for a task without an id, such as `task1` | `write` for `Write the deck :write, 2026-01-05, 5d` |
| The label of a section | The name of the section | `Build` |

## Timeline

A timeline has no edges. A section and a period are containers, so a part of a period shows
its events too:

| Element of a timeline | Name | Example |
| --- | --- | --- |
| A section | Its name | `Early` |
| A period, with its line and its dot | Its text. It has its section as its parent. | `2025` |
| An event | The period, `/` and the number of the event in the period, from 1 | `2025/2` for `Diagrams` in `2025 : Charts : Diagrams` |

## User journey

A user journey has no edges. A section is a container:

| Element of a user journey | Name | Example |
| --- | --- | --- |
| A section | Its name | `Before` |
| A task | Its text. It has its section as its parent. | `Write the deck` |
| An item in the legend of the actors | The name of the actor | `Presenter` |

The line of the scores and the faces on it show at each step.

## Pie

A pie has no edges. Each slice is a node:

| Element of a pie | Name | Example |
| --- | --- | --- |
| A slice, with its item of the legend | Its label | `Slides` for `"Slides" : 40` |

The labels of the percentages show at each step.

## XY chart

An XY chart has no edges. Each series is a node, with its bars or its line and points:

| Element of an XY chart | Name | Example |
| --- | --- | --- |
| A series with a title | Its title | `Shop` for `bar "Shop" [30, 60, 80]` |
| A series without a title | Its type and its number among the series of that type, from 1 | `line1` for the first `line`, `bar2` for the second `bar` |

The axes and the grid show at each step.

## Quadrant chart

A quadrant chart has no edges. Each quadrant and each point is a node:

| Element of a quadrant chart | Name | Example |
| --- | --- | --- |
| A quadrant | `quadrant-` and its number, as the source names it | `quadrant-2` |
| A point, with its label | Its text | `Charts` for `Charts: [0.3, 0.8]` |

The axes show at each step.

## Radar chart

A radar chart has no edges. Each curve and the label of each axis is a node:

| Element of a radar chart | Name | Example |
| --- | --- | --- |
| A curve, with its item of the legend | Its name in the source | `x` for `curve x["Expresso"]{4, 3, 5}` |
| The label of an axis | `axis-` and the name of the axis | `axis-a` for `axis a["Speed"]` |

The grid and the lines of the axes show at each step.

## Sankey diagram

A sankey diagram names a link by its source and its target:

| Element of a sankey diagram | Name | Example |
| --- | --- | --- |
| A node, with its label | Its name | `Revenue` |
| A link | The source, `->` and the target. The value of the link is its label. | `Sales->Revenue` for `Sales,Revenue,60` |

## Treemap

A treemap has no edges. A section is a container:

| Element of a treemap | Name | Example |
| --- | --- | --- |
| A section | Its name. It has the section around it as its parent. | `Code` |
| A leaf | Its name. It has its section as its parent. | `Elixir` for `"Elixir": 70` |

Two leaves with the same name in two sections get the same name, so a part shows both.

## Tree view

A tree view has no edges. A directory is a container:

| Element of a tree view | Name | Example |
| --- | --- | --- |
| A directory | Its name without the `/`. It has the directory around it as its parent. | `lib` for `lib/` |
| A file | Its name. It has its directory as its parent. | `mix.exs` |

Two files with the same name in two directories get the same name, so a part shows both.

## Packet diagram

A packet diagram has no edges. Each field is a node:

| Element of a packet diagram | Name | Example |
| --- | --- | --- |
| A field | Its first bit, `-` and its last bit | `0-15` for `0-15: "Source Port"` |
| A field that wraps to the next row | One name for each row | `16-31` and `32-47` for `16-47: "Data"` |

The name is the range of bits, because two fields can have the same label, such as
`Reserved`.

## Venn diagram

A Venn diagram has no edges. A set, an intersection and a text are nodes:

| Element of a Venn diagram | Name | Example |
| --- | --- | --- |
| A set, with its circle and its label | Its name | `Desirable` |
| The label of an intersection | The sets, with `\|` between them | `Desirable\|Feasible` for `union Desirable,Feasible["Buildable"]` |
| A text in a set | Its id | `D1` for `text D1["Users ask"]` |

An intersection has no shape of its own, so its part shows its label.

## Ishikawa diagram

An Ishikawa diagram has no edges. The head and each category are nodes:

| Element of an Ishikawa diagram | Name | Example |
| --- | --- | --- |
| The head, the effect | Its text | `A slow deck` |
| A category, with its bone and its causes | Its text | `Assets` |

A cause has no part of its own, so it shows with its category. The spine shows at each step.

## Event model

An event model names a box by the id of its time frame, because two time frames can show
the same entity. A lane is a container:

| Element of an event model | Name | Example |
| --- | --- | --- |
| A lane | Its label | `Events`, `UI/Automation` |
| A box of a time frame | The id of its time frame. It has its lane as its parent. | `02` for `timeframe 02 command AddSlide` |
| A relation | The source, `->` and the target | `01->02` |

## Cynefin diagram

A Cynefin diagram names a transition by its two domains. A domain is a container:

| Element of a Cynefin diagram | Name | Example |
| --- | --- | --- |
| A domain, with its region and its label | Its name | `complex`, `confusion` |
| An item | Its label. It has its domain as its parent. | `User research` |
| A transition | The two domains and `->` | `complex->complicated` |

Each of the five domains is a part, and a domain with no items is a part too.

## Railroad diagram

A railroad diagram has no edges. A rule is a container:

| Element of a railroad diagram | Name | Example |
| --- | --- | --- |
| A rule, with its track | Its name | `heading` for `heading = "#" "words" ;` |
| A reference to a rule | The name of the rule, `/` and the number of the reference, from 1, in the order of the rules and of their definitions. It has its rule as its parent. | `heading/2` |

A terminal, such as `"#"`, shows with its rule.

## Wardley map

A Wardley map names a link by its source and its target:

| Element of a Wardley map | Name | Example |
| --- | --- | --- |
| An anchor or a component, with the arrow of its evolution | Its name | `Renderer` for `component Renderer [0.50, 0.40]` |
| A link | The source, `->` and the target | `Deck->Renderer` for `Deck -> Renderer` |

The frame, the stages and the notes show at each step.

## Kanban board

A kanban board has no edges. A column is a container:

| Element of a kanban board | Name | Example |
| --- | --- | --- |
| A column | Its id | `todo` for `todo[To do]` |
| A card | Its id, or its text for a card without an id. It has its column as its parent. | `charts` for `charts[Add the charts]` |
