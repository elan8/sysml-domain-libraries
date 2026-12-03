# Document composition

`Elan8::Documents` supplies generic metadata for native SysML v2 view usages.
The defining package is `Documents`, publicly imported by `Elan8`, following
the domain library's namespace convention. Consumers identify resolved metadata
definitions in `Documents`, regardless of the importing namespace.

```sysml
package ProjectDocuments {
    private import Elan8::Documents::*;
    view specification {
        @Document { title = "System specification"; number = "SRS-001"; }
        view introduction {
            @Section { title = "Introduction"; }
            doc /* Purpose and scope of the system. */
        }
        view structure : InterconnectionView {
            @Section { title = "Structure"; }
            @Diagram { depth = 2; }
            expose Vehicle::vehicle;
        }
    }
}
```

A document is a view annotated with `Document`; nested views define sections in
authored order. `Section` supplies a title, `Prose` references Markdown, `Figure`
references SVG, `Diagram` limits how many levels a diagram view draws open,
`Table` presents exposed elements. Domain libraries 0.10.0 provide named table
presets and typed `Column` metadata. These metadata definitions
do not duplicate the engineering model or prescribe a rendering engine.

For a requirements table, replace `@RequirementTable` with
`@Table { preset = TablePreset::requirements; }`. For a custom table, put
`@Table` and one `@Column` annotation per column on the same view. For example,
`@Column { title = "Requirement"; source = ColumnSource::shortId; }` selects
the short ID. Use `modelFeature` or `metadataFeature` to reference a feature
and `through` to read it from related elements. The view's `expose` and
`filter` clauses select the rows.

Use the same library version in the editor and consuming tool. Earlier library
releases support the previous string-based table vocabulary. Migrate former
`Doc42::*` imports to `Elan8::Documents::*` and remove vendored copies of the
document vocabulary.

The language baseline remains OMG SysML v2.0; these are domain metadata,
not additions to the language syntax. Validate with `scripts/validate_spec42.py`.
