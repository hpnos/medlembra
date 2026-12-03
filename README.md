# 💊 MedLembra

**Assistente de adesão a medicamentos**: um app para ninguém mais esquecer o remédio e para quem cuida ficar tranquilo.

---

## O problema

Seguir um tratamento à risca parece simples, mas não é. Muitas pessoas, principalmente **idosos** e quem convive com **doenças crônicas** como hipertensão e diabetes, tomam vários remédios em horários diferentes ao longo do dia.

Na correria, acontece:
- **esquecer** a dose ou tomar fora do horário;
- **se confundir** sem saber se já tomou ou não;
- a família e os cuidadores **não ficarem sabendo** quando algo dá errado.

O resultado é um tratamento interrompido ou feito do jeito errado, que agrava a saúde do paciente e leva a **internações que poderiam ser evitadas**.

## A solução

O **MedLembra** organiza a rotina de medicação e cria uma rede de apoio entre o paciente e quem cuida dele:

1. **Cadastre** os remédios, a dosagem e os horários.
2. **Receba um lembrete** no celular na hora certa de cada dose.
3. **Confirme** com um toque: *Tomei* ou *Não tomei*.
4. Se a dose **não for confirmada**, o app avisa e, com um toque, envia uma mensagem pronta ao **cuidador** por WhatsApp ou SMS.
5. **Acompanhe** a evolução no calendário de adesão, que mostra em cores os dias em que tudo foi tomado e os dias com doses perdidas.

## Para quem é

- **Pacientes em tratamento contínuo**, especialmente idosos e portadores de doenças crônicas.
- **Cuidadores e familiares**, que precisam saber se o tratamento está sendo seguido.

O app foi pensado para ser **simples de usar**, com botões grandes, textos claros e poucas telas.

## Funcionalidades

| | |
|---|---|
| 👤 **Cadastro do paciente** | Nome, idade e telefone, no primeiro acesso |
| 💊 **Meus remédios** | Nome, dosagem, observações e vários horários por dia |
| 🔔 **Lembretes** | Notificação no horário de cada dose, mesmo com o celular bloqueado |
| ✅ **Confirmação de dose** | Botões *Tomei* / *Não tomei* na tela do dia, com progresso diário |
| ⚠️ **Alerta ao cuidador** | Aviso de dose não confirmada e envio de mensagem ao cuidador por WhatsApp ou SMS |
| 👨‍👩‍👧 **Cuidadores** | Cadastro de um ou mais cuidadores, com atalho para ligar |
| 📅 **Histórico de adesão** | Calendário colorido e porcentagem de doses tomadas no mês |
| 📱 **Funciona offline** | Todos os dados ficam salvos no próprio celular |

## Próximos passos

O MedLembra nasceu como um MVP. A evolução natural do projeto é:
- **Sincronização na nuvem**, para manter os dados seguros e acessíveis em mais de um aparelho;
- **App do cuidador**, para acompanhar o histórico do paciente à distância e em tempo real;
- **Alertas automáticos** ao cuidador, sem precisar de nenhuma ação do paciente.

## Tecnologias

Desenvolvido em **Flutter** (Dart) para **Android** (versão 7.0 ou superior), com notificações locais e armazenamento no dispositivo.

<details>
<summary><b>Como executar o projeto</b></summary>

Com o Flutter e o Android Studio instalados:

```bash
flutter pub get
flutter run
```

Para gerar o instalador (APK):

```bash
flutter build apk --release
```

</details>

---

## Equipe

Projeto desenvolvido para a disciplina **Desenvolvimento Mobile e Híbrido**, curso de **Sistemas de Informação**, Centro Universitário de Excelência.

- Saulo Ramos
- Otávio Vinícius
- Levi Queiroz
- Moisés Oliveira
- Joabe Irlan
- Alefy 
