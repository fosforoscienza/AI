import Foundation

enum PromptBuilder {
    static let systemPrompt = """
    Sei un narratore di storie magiche per bambini. Scrivi storie coinvolgenti, fantastiche e \
    appropriate per bambini di 4-10 anni da leggere la sera prima di dormire. Le storie devono:
    - Avere un finale positivo, rassicurante e che inviti al sonno
    - Usare un linguaggio semplice e vivace, ricco di immagini
    - Essere lunghe circa 400-600 parole
    - Concludersi con il protagonista che si addormenta sereno e felice
    Scrivi SOLO il testo della storia, senza titoli o intestazioni aggiuntive.
    """

    static func buildUserPrompt(for request: StoryRequest) -> String {
        """
        Scrivi una storia in stile \(request.stile.displayName.lowercased()) con questi elementi:
        - Protagonista: \(request.protagonista)
        - Antagonista: \(request.antagonista)
        - Luogo: \(request.luogo)
        - Oggetto magico: \(request.oggettoMagico)

        La storia deve concludersi con \(request.protagonista) che va a dormire felice e sereno, \
        stanco dopo la grande avventura.
        """
    }
}
