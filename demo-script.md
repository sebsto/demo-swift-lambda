# Demo Script - RomanAPI

## Partie 1 — Hummingbird dans Docker

1. Montrer le code source
   - `Sources/RomanConverter/RomanConverter.swift` — la fonction `toRoman`
   - `Sources/RomanConverter/AsciiArt.swift` — la fonction `toAsciiArt`
   - `Sources/RomanAPI/RomanAPI.swift` — le serveur Hummingbird avec les routes

2. Montrer le `Dockerfile` — build sur `swift:6.2-amazonlinux2`, runtime sur `amazonlinux:2023`

3. Builder l'image Docker
   ```bash
   make build
   ```

4. Lancer le container
   ```bash
   make run
   ```

5. Convertir un nombre en chiffre romain
   ```bash
   http GET :8080/roman/2025
   ```
   Résultat attendu : `MMXXV`

6. Afficher en ASCII art
   ```bash
   http GET :8080/roman/2025/ascii
   ```

7. Arrêter le container (dans un autre terminal)
   ```bash
   make stop
   ```

## Partie 2 — Déployer Hummingbird sur Lambda

8. Ouvrir `Dockerfile` et décommenter la ligne du Lambda Web Adapter :
   ```dockerfile
   COPY --from=public.ecr.aws/awsguru/aws-lambda-adapter:1.0.0-rc1 /lambda-adapter /opt/extensions/lambda-adapter
   ```
   C'est tout. Aucun changement dans le code Swift.

   Si il y a une erreur d'athentification `finch`:

   ```sh
   aws ecr-public get-login-password --region us-east-1 | finch login --username AWS --password-stdin public.ecr.aws
   finch pull public.ecr.aws/awsguru/aws-lambda-adapter:1.0.0-rc1
   ```


9. Montrer `template-hb.yaml` — PackageType Image, les 3 routes HTTP API, référence au Dockerfile

10. Builder et déployer sur Lambda
    ```bash
    sam build --template-file template-hb.yaml
    sam deploy --guided --resolve-image-repos
    ```

11. Tester l'API déployée (récupérer l'URL dans les outputs SAM)
    ```bash
    http GET https://<api-id>.execute-api.<region>.amazonaws.com/roman/2025
    ```
    ```bash
    http GET https://<api-id>.execute-api.<region>.amazonaws.com/roman/2025/ascii
    ```

## Partie 3 — Écrire une vraie fonction Lambda en Swift

12. Écrire le code de la fonction Lambda dans `Sources/RomanLambda/main.swift` :

    ```swift
    import AWSLambdaEvents
    import AWSLambdaRuntime
    import RomanConverter

    let runtime = LambdaRuntime {
        (event: APIGatewayV2Request, context: LambdaContext) -> APIGatewayV2Response in

        guard let param = event.pathParameters["number"],
              let number = Int(param), number > 0 else {
            return APIGatewayV2Response(
                statusCode: .badRequest,
                body: "Provide a positive integer"
            )
        }

        let roman = toRoman(number)
        let isAscii = event.rawPath.hasSuffix("/ascii")
        let body = isAscii ? toAsciiArt(roman) : roman

        return APIGatewayV2Response(statusCode: .ok, body: body)
    }

    try await runtime.run()
    ```

13. Tester en local — lancer le runtime Lambda local
    ```bash
    swift run RomanLambda
    ```

14. Montrer le fichier de test `events/api-event.json` :

    ```json
    {
      "version": "2.0",
      "routeKey": "GET /roman/{number}",
      "rawPath": "/roman/42",
      "rawQueryString": "",
      "headers": {
        "content-type": "application/json"
      },
      "pathParameters": {
        "number": "42"
      },
      "requestContext": {
        "accountId": "123456789012",
        "apiId": "api-id",
        "domainName": "id.execute-api.us-east-1.amazonaws.com",
        "domainPrefix": "id",
        "http": {
          "method": "GET",
          "path": "/roman/42",
          "protocol": "HTTP/1.1",
          "sourceIp": "127.0.0.1",
          "userAgent": "curl/8.4.0"
        },
        "requestId": "id",
        "routeKey": "GET /roman/{number}",
        "stage": "$default",
        "time": "16/Mar/2026:00:00:00 +0000",
        "timeEpoch": 1773878400000
      },
      "isBase64Encoded": false
    }
    ```

15. Invoquer la fonction en local (dans un autre terminal)
    ```bash
    http POST :7000/invoke < events/api-event.json
    ```
    Résultat attendu : `{"statusCode": 200, "body": "XLII"}`

16. Archiver pour Lambda
    ```bash
    swift package archive --allow-network-connections docker --products RomanLambda 
    ```

17. Montrer `template-la.yaml` — Runtime `provided.al2023`, CodeUri vers le zip, route HTTP API

18. Déployer sur Lambda
    ```bash
    sam deploy --template-file template-la.yaml --guided
    ```

19. Tester l'API déployée (récupérer l'URL dans les outputs SAM)
    ```bash
    http GET https://<api-id>.execute-api.<region>.amazonaws.com/roman/2025
    ```
    Résultat attendu : `MMXXV`
