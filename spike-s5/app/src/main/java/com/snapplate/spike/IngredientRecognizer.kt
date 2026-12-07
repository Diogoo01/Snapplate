package com.snapplate.spike

import android.graphics.Bitmap
import com.google.firebase.Firebase
import com.google.firebase.ai.ai
import com.google.firebase.ai.type.GenerativeBackend
import com.google.firebase.ai.type.Schema
import com.google.firebase.ai.type.content
import com.google.firebase.ai.type.generationConfig

/**
 * Spike S5 (#6): call Gemini through Firebase AI Logic (no API key in the app).
 *
 * Mirrors evals/schema.json and evals/prompts/identify-ingredients-v3.txt (ADR-009, ADR-010).
 * The SDK schema supports fewer keywords than JSON Schema (no minimum/maximum),
 * so range checks stay in app-side validation.
 */
object IngredientRecognizer {

    private const val MODEL = "gemini-3.5-flash-lite"

    private val units = listOf("unidade", "g", "kg", "ml", "l", "embalagem")

    private val responseSchema = Schema.obj(
        mapOf(
            "photoQuality" to Schema.obj(
                mapOf(
                    "rating" to Schema.enumeration(listOf("good", "poor")),
                    "reason" to Schema.string(description = "Motivo curto em português de Portugal."),
                ),
            ),
            "ingredients" to Schema.array(
                Schema.obj(
                    mapOf(
                        "name" to Schema.string(description = "Nome genérico em português de Portugal, singular, minúsculas."),
                        "quantity" to Schema.obj(
                            mapOf(
                                "amount" to Schema.double(),
                                "unit" to Schema.enumeration(units),
                            ),
                        ),
                        "confidence" to Schema.double(),
                    ),
                ),
            ),
        ),
    )

    private val model by lazy {
        Firebase.ai(backend = GenerativeBackend.googleAI(), useLimitedUseAppCheckTokens = true)
            .generativeModel(
                modelName = MODEL,
                generationConfig = generationConfig {
                    responseMimeType = "application/json"
                    responseSchema = this@IngredientRecognizer.responseSchema
                    temperature = 0f
                },
            )
    }

    /** Returns the raw JSON text from the model; throws on network / App Check / quota errors. */
    suspend fun recognize(photo: Bitmap): String {
        val response = model.generateContent(
            content {
                image(photo)
                text(PROMPT)
            },
        )
        return response.text ?: error("Resposta vazia do modelo")
    }

    private val PROMPT = """
        És um assistente de cozinha. Analisa esta foto de um frigorífico, despensa ou bancada e lista todos os alimentos e bebidas que lá estão.
        Método:
        1. Percorre a imagem por zonas: prateleira a prateleira, de cima para baixo, incluindo a porta, o fundo e os cantos.
        2. Em cada zona, lê os rótulos e textos das embalagens (pacotes, frascos, latas, garrafas, caixas, sacos) para identificar o produto, mesmo que a embalagem esteja fechada.
        3. Inclui itens pequenos ou parcialmente tapados se os conseguires reconhecer.
        Regras:
        - Inclui apenas alimentos e bebidas; ignora objetos que não se comem (medicamentos, produtos de limpeza, decoração), mesmo que pareçam alimentos.
        - Não adivinhes o conteúdo de recipientes opacos sem rótulo.
        - Usa o nome genérico do produto, nunca a marca.
        - Estima a quantidade visível: amount é um número maior que 0 e unit é uma de: unidade, g, kg, ml, l, embalagem.
        - confidence vai de 0 a 1; usa valores baixos quando não tens a certeza.
        - photoQuality.rating é 'poor' se a foto não permitir identificar bem os ingredientes (pouca luz, desfocada, demasiado longe); reason explica em poucas palavras.
    """.trimIndent()
}
