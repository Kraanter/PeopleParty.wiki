
# Beschrijving

Een manier om data een data payload op te slaan als student met een bepaald studentnummer. Dezelfde playload moet ook worden opgeslagen als docent met een bepaald docentnummer. 

De data payload is een beoordeling van een opdracht die de student heeft gemaakt. De beoordeling bestaat uit een cijfer en een opmerking.

De student en docent hebben allebei een eigen nummer. De student heeft een studentnummer en de docent heeft een docentnummer. Doormiddel van dit nummer moet de data payload kunnen worden opgehaald.

De data payload moet geëncrypt worden voordat deze wordt opgeslagen. Ook de studentnummer en docentnummer moeten geëncrypt worden voordat deze worden opgeslagen. Deze mogen niet in plain text worden opgeslagen.

# Oplossing

De data payload wordt geëncrypt en opgeslagen in een database. De studentnummer en docentnummer worden geëncrypt en opgeslagen in een andere database.

Er moet gebruik gemaakt worden van een encryptie algoritme waarbij public en private keys worden gebruikt. De public key wordt gebruikt om de data te encrypten en de private key wordt gebruikt om de data te decrypten.

De studentnummer en docentnummer worden geëncrypt met een andere encryptie algoritme. Deze data wordt geëncrypt met een symmetrisch encryptie algoritme. De data wordt geëncrypt met een wachtwoord en dit wachtwoord wordt geëncrypt met een public key. De private key wordt gebruikt om het wachtwoord te decrypten en daarmee de data te decrypten.

# Alternatieven

Een alternatief is om de data payload en de studentnummer en docentnummer te encrypten met hetzelfde encryptie algoritme. Dit is minder veilig omdat de data payload en de studentnummer en docentnummer in dezelfde database worden opgeslagen. Als de database wordt gehackt, kan de hacker de data payload en de studentnummer en docentnummer in plain text zien.

# Diagram

```plantuml
@startuml
@startuml
[*] --> Start

state Start {
    [*] --> EnterStudentNumber
}

state EnterStudentNumber {
    Student -> System : Voert studentnummer in
    System -> EnterTeacherNumber : Valideer studentnummer
}

state EnterTeacherNumber {
    Teacher -> System : Voert docentnummer in
    System -> EnterDataPayload : Valideer docentnummer
}

state EnterDataPayload {
    Student -> System : Voert data payload in (cijfer + opmerking)
    System -> GenerateHashes : Valideer data payload
}

state GenerateHashes {
    System -> HashFunction : Genereer SHA-256 hash van studentnummer
    System -> HashFunction : Genereer SHA-256 hash van docentnummer
    HashFunction -> System : Retourneert student_hash en teacher_hash
    System -> GenerateAESKey : Ga verder
}

state GenerateAESKey {
    System -> AES : Genereer AES-sleutel op basis van studentnummer + docentnummer
    AES -> System : Retourneert AES-sleutel
    System -> EncryptPayload : Ga verder
}

state EncryptPayload {
    System -> AES : Versleutel data payload
    AES -> System : Retourneert encrypted_payload en iv
    System -> EncryptIdentifiers : Ga verder
}

state EncryptIdentifiers {
    System -> RSA : Versleutel studentnummer met publieke sleutel
    System -> RSA : Versleutel docentnummer met publieke sleutel
    RSA -> System : Retourneert encrypted_student_number en encrypted_teacher_number
    System -> StoreInDatabase : Ga verder
}

state StoreInDatabase {
    System -> Database : Sla gegevens op
    Database -> System : Bevestiging van opslag
    System -> WaitForRequest : Ga naar wachttoestand
}

state WaitForRequest {
    Student -> System : Vraagt data payload op
    System -> FetchFromDatabase : Zoek gegevens op met student_hash en teacher_hash
}

state FetchFromDatabase {
    System -> Database : Zoek gegevens op
    Database -> System : Retourneert encrypted_payload en iv
    System -> GenerateAESKeyForDecryption : Ga verder
}

state GenerateAESKeyForDecryption {
    System -> AES : Genereer AES-sleutel op basis van studentnummer + docentnummer
    AES -> System : Retourneert AES-sleutel
    System -> DecryptPayload : Ga verder
}

state DecryptPayload {
    System -> AES : Ontsleutel data payload met encrypted_payload en iv
    AES -> System : Retourneert decrypted_payload
    System -> ReturnPayload : Geef payload terug aan student
}

state ReturnPayload {
    System -> Student : Geeft decrypted_payload terug
    [*] --> WaitForRequest
}

@enduml


@enduml
```