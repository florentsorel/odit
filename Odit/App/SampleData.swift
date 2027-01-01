import Foundation
import OditCore

enum SampleData {
    static let agents = [
        Agent(id: "Claude Code", isInstalled: true),
        Agent(id: "Codex", isInstalled: true),
        Agent(id: "Gemini CLI", isInstalled: true),
        Agent(id: "Cursor Agent", isInstalled: false),
    ]

    static let organizations = [
        Organization(id: "acme-devops"),
        Organization(id: "acme-apps"),
        Organization(id: "octocat"),
    ]

    static let repositories = [
        repository("acme-devops", "payments", isPriority: true, auditedHoursAgo: 2),
        repository("acme-devops", "auth-service", isPriority: true, auditedHoursAgo: 5),
        repository("acme-devops", "backoffice", auditedHoursAgo: 26),
        repository("acme-devops", "event-archiver", auditedHoursAgo: 30),
        repository("acme-devops", "tracker", auditedHoursAgo: 49),
        repository("acme-devops", "edge-proxy", mode: .manual, auditedHoursAgo: 240),
        repository("acme-devops", "db-migrations", mode: .manual),
        repository("acme-devops", "infrastructure"),
        repository("acme-devops", "design-system", mode: .manual),
        repository("acme-devops", "ci-workflows"),
        repository("acme-devops", "reporting-api"),
        repository("acme-devops", "search-indexer"),
        repository("acme-apps", "mobile-app", isIncluded: false),
        repository("acme-apps", "newsletter", isIncluded: false),
        repository("acme-apps", "docs-site", isIncluded: false),
        repository("acme-apps", "invoice-check", isIncluded: false),
        repository("octocat", "dotfiles", isIncluded: false),
        repository("octocat", "side-project", isIncluded: false),
    ]

    static let findings = [
        Finding(
            id: "AUD-0007",
            title: "Pods redémarrés faute de mémoire",
            repositoryID: "acme-devops/payments",
            category: .reliability,
            severity: .critical,
            impact: 4, exposure: 4, confidence: 5, effort: 2,
            proof: "14 OOMKilled en 24 h sur le déploiement payments. La limite est à 512 Mi, le pic mesuré à 540 Mi.",
            fix: "Relever la limite à 768 Mi et supprimer la copie du payload dans le décodeur."
        ),
        Finding(
            id: "AUD-0004",
            title: "Client HTTP sans timeout",
            repositoryID: "acme-devops/payments",
            category: .reliability,
            severity: .high,
            impact: 4, exposure: 3, confidence: 4, effort: 1,
            proof: "Le client créé dans http/client.go n'a ni timeout ni contexte. Un service lent bloque un thread jusqu'à la fermeture TCP.",
            fix: "Donner au client un timeout de 800 ms et propager le contexte de la requête."
        ),
        Finding(
            id: "AUD-0009",
            title: "Une requête SQL par ligne affichée",
            repositoryID: "acme-devops/backoffice",
            category: .performance,
            severity: .medium,
            impact: 3, exposure: 3, confidence: 5, effort: 2,
            proof: "La liste des commandes charge chaque client dans une boucle : 101 requêtes pour une page de 100 lignes.",
            fix: "Charger les clients de la page en une seule requête."
        ),
        Finding(
            id: "AUD-0011",
            title: "CPU réservé mais presque pas utilisé",
            repositoryID: "acme-devops/event-archiver",
            category: .cost,
            severity: .medium,
            impact: 3, exposure: 2, confidence: 4, effort: 1,
            proof: "2 vCPU demandés par pod, 0,2 utilisé au 95e centile sur 7 jours.",
            fix: "Réduire la réservation à 0,5 vCPU."
        ),
        Finding(
            id: "AUD-0002",
            title: "Erreur de désérialisation toutes les minutes",
            repositoryID: "acme-devops/tracker",
            category: .errors,
            severity: .low,
            impact: 2, exposure: 2, confidence: 5, effort: 2,
            proof: "1 440 erreurs « unknown field metadata_v3 » en 24 h, depuis le 12 décembre.",
            fix: "Ajouter le champ au schéma ou l'ignorer explicitement.",
            status: .ticketCreated
        ),
        Finding(
            id: "AUD-0001",
            title: "Index manquant sur la table des événements",
            repositoryID: "acme-devops/auth-service",
            category: .performance,
            severity: .high,
            impact: 4, exposure: 4, confidence: 4, effort: 2,
            proof: "La requête de comptage par commande parcourt toute la table : 1,8 s en moyenne.",
            fix: "Créer un index sur (order_id, created_at).",
            status: .fixed
        ),
        Finding(
            id: "AUD-0012",
            title: "Jeton d'API écrit dans les logs",
            repositoryID: "acme-devops/auth-service",
            category: .security,
            severity: .high,
            impact: 4, exposure: 3, confidence: 5, effort: 1,
            proof: "Le middleware de log écrit l'en-tête Authorization en clair : 3 200 lignes concernées en 24 h.",
            fix: "Masquer l'en-tête avant l'écriture et renouveler les jetons exposés."
        ),
    ]

    private static func repository(
        _ organization: String,
        _ name: String,
        isIncluded: Bool = true,
        mode: AuditMode = .automatic,
        isPriority: Bool = false,
        auditedHoursAgo: Double? = nil
    ) -> Repository {
        Repository(
            organizationID: organization,
            name: name,
            isIncluded: isIncluded,
            mode: mode,
            isPriority: isPriority,
            lastAudit: auditedHoursAgo.map { Date.now.addingTimeInterval(-$0 * 3600) }
        )
    }
}
