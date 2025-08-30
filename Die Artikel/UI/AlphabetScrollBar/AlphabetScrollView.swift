import SwiftUI

public struct AlphabetScrollView<Element: Alphabetizable, Cell: View>: View {
    let collectionDisplayMode: CollectionDisplayMode // Display mode for the collection (List or Grid).
    let collection: [Element] // The collection of alphabetizable elements.
    let sectionHeaderFont: Font // Font for the section header (alphabet headers).
    let sectionHeaderForegroundColor: Color // Color for the section header (alphabet headers).
    let resultAnchor: UnitPoint // The anchor point for scrolling to the selected letter.
    let cell: (Element) -> Cell // The cell view for each element in the collection.
	
    private var onDelete: ((IndexSet) -> Void)? = nil
  
    // Initialization of AlphabetizedList.
    public init(collectionDisplayMode: CollectionDisplayMode,
                collection: [Element],
                sectionHeaderFont: Font,
                sectionHeaderForegroundColor: Color,
                resultAnchor: UnitPoint,
                onDelete: ((IndexSet) -> Void)? = nil,
                @ViewBuilder cell: @escaping (Element) -> Cell)
    {
        self.collectionDisplayMode = collectionDisplayMode
        self.collection = collection
        self.sectionHeaderFont = sectionHeaderFont
        self.sectionHeaderForegroundColor = sectionHeaderForegroundColor
        self.cell = cell
        self.onDelete = onDelete
        self.resultAnchor = resultAnchor
    }
	
    // Grouping the collection based on the first letter of each item.
    private var groupedCollection: [(String, [Element])] {
        let sortedItems = collection.sorted { $0.name < $1.name }
        let grouped = Dictionary(grouping: sortedItems) { String($0.name.prefix(1)) }
    
        return grouped.sorted { $0.0 < $1.0 }
    }
  
    // Extracting the alphabet (section headers) from the grouped collection.
    private var alphabet: [String] {
        var a: [String] = []
        for groupedCollection in groupedCollection {
            a.append(groupedCollection.0)
        }
        return a
    }
  
    // State to store the selected letter from the section index.
    @State private var selectedLetter = ""
  
    // Main body of the view.
    public var body: some View {
        ScrollViewReader { pageScroller in
            Group {
                // Show the collection as a List.
                if collectionDisplayMode == .asList {
                    asList
                }
                // Show the collection as a Grid.
                else if collectionDisplayMode == .asGrid {
                    asGrid
                }
            }
            .padding(.trailing, 12.0)
            // Overlay the SectionIndexTitles for alphabetical indexing.
            .overlay {
                HStack {
                    Spacer()
                    // Show the section index titles based on the alphabet.
                    SectionIndexTitles(alphabet: alphabet, selectedLetter: $selectedLetter, pageScroller: pageScroller, anchor: resultAnchor)
                }
            }
        }
        .padding(.top, 0)
    }
  
    // View for displaying the collection as a List.
    @ViewBuilder
    private var asList: some View {
        List(Array(groupedCollection.enumerated()), id:\.element.0) { (sectionIndex, section) in
            Text(section.0)
                .id(section.0)
                .frame(maxWidth: .infinity, alignment: .leading)
                .font(sectionHeaderFont)
                .foregroundColor(sectionHeaderForegroundColor)
      
            ForEach(section.1) { element in
                cell(element)
            }.onDelete { selectedElementsIndicies in
                // We are calling onDelete on a sublist. Calculate the offset in the full data list of the
                // elemented that is being deleted
                let offset = sectionIndex == 0 ? 0 : groupedCollection[0 ..< sectionIndex].reduce(0) { acc, curr in
                    acc + curr.1.count
                }
                self.onDelete?(IndexSet(selectedElementsIndicies.map { index in index + offset }))
            }
        }
        .scrollIndicators(.hidden)
    }
  
    // View for displaying the collection as a Grid.
    @ViewBuilder
    private var asGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 300))]) {
            ForEach(groupedCollection, id: \.0) { section in
                Text(section.0)
                    .id(section.0)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .font(sectionHeaderFont)
                    .foregroundColor(sectionHeaderForegroundColor)
        
                ForEach(section.1) { element in
                    cell(element)
                }
            }
        }
    }
}
