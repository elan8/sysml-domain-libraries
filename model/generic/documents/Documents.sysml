package Documents {
    doc /* Reusable document composition metadata, exported as Elan8::Documents.
         * Document views compose sections in authored order; consumers interpret the metadata. */

    private import Base::Anything;
    private import ScalarValues::String;
    private import ScalarValues::Natural;

    metadata def Document {
        doc /* Marks a view usage as a document. Its nested views are the document's
             * sections, in authored order. */
        attribute title : String;
        attribute subtitle : String [0..1];
        attribute organization : String [0..1];
        attribute number : String [0..1];
        attribute revision : String [0..1];
        attribute status : String [0..1];
        attribute template : String [0..1];
    }

    metadata def Section {
        doc /* Presentation data for a section (a view nested in a document view). Without it,
             * the section's title is the view's declared name as written. */
        attribute title : String;
    }

    metadata def Prose {
        doc /* Includes a Markdown file as prose of the annotated section, after its `doc`
             * comments. The path is relative to the file containing the annotation and must stay
             * inside the workspace. */
        attribute file : String;
    }

    metadata def Figure {
        doc /* Includes an authored SVG drawing as a figure of the annotated section, after its
             * prose. The path is relative to the file containing the annotation and must stay
             * inside the workspace. An authored figure is not checked against the model. */
        attribute file : String;
        attribute caption : String [0..1];
    }

    metadata def Diagram {
        doc /* Presentation data for the diagram drawn from the annotated section, a view typed by
             * a view definition such as `InterconnectionView`. `depth` is how many levels of
             * members are drawn below the exposed elements; deeper content is drawn closed. Without
             * it, every level the view exposes is drawn. */
        attribute depth : Natural [0..1];
    }

    enum def TablePreset {
        enum requirements;
        enum verificationMatrix;
    }

    enum def ColumnSource {
        enum shortId;
        enum name;
        enum qualifiedName;
        enum elementKind;
        enum text;
        enum types;
        enum owner;
        enum satisfiedBy;
        enum verifiedBy;
        enum verifies;
        enum derivedFrom;
        enum derives;
        enum original;
        enum derivedRequirements;
        enum verdict;
        enum verdictTime;
        enum verdictState;
        enum verdictCharge;
        enum verdictDetail;
        enum verdictSampling;
    }

    enum def ColumnRelation {
        enum types;
        enum owner;
        enum satisfiedBy;
        enum verifiedBy;
        enum verifies;
        enum derivedFrom;
        enum derives;
        enum original;
        enum derivedRequirements;
    }

    enum def SortDirection {
        enum ascending;
        enum descending;
    }

    metadata def Table {
        doc /* Presents the elements selected by this view. A preset supplies the columns.
             * For a custom table, annotate the same view with one Column per output column.
             * verdicts is a run result JSON path relative to the annotation, inside the workspace. */
        attribute preset : TablePreset [0..1];
        attribute caption : String [0..1];
        attribute verdicts : String [0..1];
    }

    metadata def Column {
        doc /* One column of the annotated view's table, in authored order. Supply one of source,
             * modelFeature or metadataFeature. An optional through relationship selects targets
             * before reading the cell. At most one column may set the row sort order. */
        attribute title : String [0..1];
        attribute source : ColumnSource [0..1];
        ref modelFeature : Anything [0..1];
        ref metadataFeature : Anything [0..1];
        attribute through : ColumnRelation [0..1];
        attribute sort : SortDirection [0..1];
    }
}
