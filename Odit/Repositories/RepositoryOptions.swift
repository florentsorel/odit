import OditCore
import SwiftUI

struct RepositoryOptions: View {
    let repository: Repository

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.related) {
                RepositoryAuditChoice(repository: repository)
                Spacer()
                RepositoryQueueControl(target: target)
            }
            VStack(alignment: .leading, spacing: Spacing.related) {
                RepositoryAuditChoice(repository: repository)
                RepositoryQueueControl(target: target)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Spacing.group)
        .padding(.vertical, Spacing.related)
    }

    private var target: RepositoryTarget {
        .repository(repository.id)
    }
}
