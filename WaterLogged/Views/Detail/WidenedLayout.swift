import SwiftUI

/// Sizes its single subview at its ideal width multiplied by `factor`, so
/// content-sized views (like the depth profile selection popover) gain
/// proportional breathing room. Flexible children absorb the extra width.
struct WidenedLayout: Layout {
	var factor: CGFloat

	func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
		guard let subview = subviews.first else { return .zero }
		let width = subview.sizeThatFits(.unspecified).width * factor
		let height = subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
		return CGSize(width: width, height: height)
	}

	func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
		subviews.first?.place(
			at: bounds.origin,
			proposal: ProposedViewSize(width: bounds.width, height: bounds.height)
		)
	}
}
