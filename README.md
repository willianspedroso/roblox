# Ultra Banheiro Roleplay Kids (Roblox Luau)

Um jogo de **Roleplay de Titans e Morphs** em **Luau**, inspirado em *Ultra Banheiro Roleplay*, feito especialmente para crianças se divertirem!

## O que tem no jogo
- **6 Personagens (Morphs)** com visual, tamanho e poderes próprios:
  - **Cameraman** — *Flash Azul*
  - **Speakerman** — *Onda Sonora*
  - **TV Man** — *Raio Roxo*
  - **Titan TV Man** — Gigante com núcleo brilhante, *Mega Raio Titan* e super pulo
  - **Titan Juggernaut** — Gigante com *Soco Sônico*
  - **Ultra Banheiro (Skibidi)** — *Turbo Giro*
- **Arena de Cidade** construída automaticamente com prédios, trampolins de super pulo, pads iluminados no chão e **Alvos Skibidi** que dão **+10 Pontos** quando atingidos pelos poderes.
- **Interface simples** na tela com botão grande de **Poder [E]** e menu rápido de personagens.

## Como rodar no Roblox Studio em 30 segundos (sem instalar nada!)
1. Abra um novo projeto (**Baseplate**) no **Roblox Studio**.
2. No menu superior, vá em **View** e ative a **Command Bar** (barra de comando lá embaixo).
3. Abra o arquivo [INSTALAR_NO_ROBLOX_STUDIO.luau](INSTALAR_NO_ROBLOX_STUDIO.luau), copie **tudo**, cole na **Command Bar** do Roblox Studio e aperte **Enter**.
4. Clique em **Play (F5)** e divirta-se com seu filho!

## Estrutura do Repositório (compatível com Rojo)
- `src/ReplicatedStorage/Shared/Characters.luau` — Lista e atributos dos personagens e poderes.
- `src/ServerScriptService/ArenaBuilder.server.luau` — Constrói a arena, pads de transformação, trampolins e alvos.
- `src/ServerScriptService/MorphAndPowers.server.luau` — Sistema de transformação (morphs), escala de Titans, poderes e pontuação.
- `src/StarterPlayer/StarterPlayerScripts/PowersClient.client.luau` — Interface (HUD) com botão de poder e menu de personagens.
- `default.project.json` — Configuração caso queira sincronizar ao vivo com o Rojo no futuro.
