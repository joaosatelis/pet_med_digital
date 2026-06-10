# PetMed Digital — Flutter + Firebase

App de prontuário médico digital para pets.

---

## 🔥 Como configurar o Firebase (passo a passo)

### 1. Criar o projeto no Firebase Studio
1. Acesse https://studio.firebase.google.com/
2. Clique em **"New project"** ou abra um existente
3. No painel esquerdo, ative:
   - **Authentication** → Email/Password → Habilitar
   - **Firestore Database** → Criar banco → Modo teste (durante desenvolvimento)

### 2. Instalar ferramentas no computador
Abra o terminal e rode:

```bash
# Firebase CLI
npm install -g firebase-tools

# FlutterFire CLI
dart pub global activate flutterfire_cli
```

### 3. Fazer login e configurar o projeto
```bash
firebase login

# Dentro da pasta do projeto Flutter:
cd petmed_digital
flutterfire configure
```

O comando vai perguntar qual projeto Firebase usar e vai **gerar automaticamente**
o arquivo `lib/firebase_options.dart` com suas chaves reais.

### 4. Instalar dependências Flutter
```bash
flutter pub get
```

### 5. Rodar o app
```bash
flutter run
```

---

## 🏗️ Estrutura do projeto

```
lib/
├── main.dart                  # Entrada + AuthWrapper
├── firebase_options.dart      # Gerado pelo flutterfire configure
├── models/
│   └── models.dart            # Pet + Registro
├── services/
│   ├── auth_service.dart      # Firebase Auth (login/cadastro/logout)
│   └── firestore_service.dart # CRUD Firestore (pets + registros)
└── screens/
    ├── auth/
    │   └── login_screen.dart  # Tela 1: Login e cadastro
    ├── home/
    │   └── home_screen.dart   # Tela 2: Lista de pets
    ├── pets/
    │   └── add_pet_screen.dart# Tela 3: Adicionar pet
    ├── prontuario/
    │   └── prontuario_screen.dart # Tela 4: Prontuário + registros
    └── lembretes/
        └── lembretes_screen.dart  # Tela 5: Lembretes
```

---

## 🔒 Regras do Firestore (segurança)

Cole isso no Firebase Console → Firestore → Regras:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /usuarios/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

Isso garante que cada tutor só acessa os dados dos seus próprios pets.

---

## 🗂️ Estrutura dos dados no Firestore

```
usuarios/
  {uid}/
    pets/
      {petId}/
        - nome: "Rex"
        - especie: "Cachorro"
        - raca: "Golden Retriever"
        - sexo: "Macho"
        - idade: 4
        - peso: 28.0
        - tutorId: "uid_do_usuario"

        registros/
          {registroId}/
            - petId: "petId"
            - tipo: "vacina"
            - titulo: "V8 + Antirrábica"
            - descricao: "Dose anual aplicada"
            - data: "2025-03-03T00:00:00.000Z"
            - veterinario: "Dr. Carlos Melo"
            - proxima: "março/2026"
```

---

## ⚙️ Arquitetura (para os slides)

- **Padrão**: MVC (Model-View-Controller via Services)
- **Armazenamento**: Firebase Firestore (nuvem, tempo real)
- **Autenticação**: Firebase Auth (email/senha)
- **Estado**: StreamBuilder (dados em tempo real do Firestore)
- **Navegação**: Navigator + NavigationBar

## 📦 Dependências principais

| Pacote | Versão | Uso |
|--------|--------|-----|
| firebase_core | ^3.6.0 | Inicialização Firebase |
| firebase_auth | ^5.3.1 | Autenticação |
| cloud_firestore | ^5.4.4 | Banco de dados |
