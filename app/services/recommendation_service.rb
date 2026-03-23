class RecommendationService
  def initialize(cart)
    @cart = cart
  end

  def get_recommendations
    return [] if @cart.cart_items.empty?

    if ENV["OPENAI_API_KEY"].present?
      products_in_cart = @cart.products.pluck(:name, :category).map { |name, cat| "#{name} (#{cat})" }.join(", ")

      client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
      begin
        response = client.chat(parameters: {
          model: "gpt-3.5-turbo",
          messages: [{ role: "user", content: "Com base nos produtos no carrinho: #{products_in_cart}, sugira 5 produtos relacionados que o usuário pode gostar. Liste apenas os nomes dos produtos, separados por vírgula." }]
        })

        recommendations_text = response.dig("choices", 0, "message", "content")
        if recommendations_text
          names = recommendations_text.split(',').map(&:strip)
          Product.where(name: names).limit(5)
        else
          []
        end
      rescue OpenAI::Error => e
        Rails.logger.error("OpenAI Rate Limit/Falha na recomendação: #{e.message}")
        return fallback_recommendations
      rescue StandardError => e
        Rails.logger.error("Erro genérico na recomendação IA: #{e.message}")
        return fallback_recommendations
      end
    else
      # Fallback: retornar produtos aleatórios não no carrinho
      Product.where.not(id: @cart.products.pluck(:id)).limit(5)
    end
  rescue => e
    # Em caso de erro, logar e usar fallback
    Rails.logger.error("Erro na recomendação IA: #{e.message}")
    fallback_recommendations
  end

  def get_recipe_suggestion
    return [] if @cart.cart_items.empty?

    if ENV['OPENAI_API_KEY'].present?
      products_in_cart = @cart.products.pluck(:name).join(', ')
      client = OpenAI::Client.new(access_token: ENV['OPENAI_API_KEY'])
      begin
        response = client.chat(parameters: {
          model: "gpt-3.5-turbo",
          messages: [{ role: "user", content: "Com base nos ingredientes no carrinho: #{products_in_cart}, sugira 4 receitas completas (nome, ingredientes e modo de preparo). Retorne um JSON com um array chamado recipes; cada receita deve conter name, ingredients (array) e instructions." }]
        })

        recipe_text = response.dig("choices", 0, "message", "content")
        parsed = JSON.parse(recipe_text) rescue nil
        parsed && parsed["recipes"] ? parsed["recipes"] : []
      rescue OpenAI::Error => e
        Rails.logger.error("OpenAI Rate Limit/Falha na receita: #{e.message}")
        fallback_recipes
      rescue StandardError => e
        Rails.logger.error("Erro genérico na receita IA: #{e.message}")
        fallback_recipes
      end
    else
      fallback_recipes
    end
  rescue => e
    Rails.logger.error("Erro na receita IA: #{e.message}")
    fallback_recipes
  end

  private

  def fallback_recommendations
    Product.where.not(id: @cart.products.pluck(:id)).limit(5)
  end

  def fallback_recipes
    [
      {
        name: "Salada Rápida de Manga",
        ingredients: ["2 mangas", "1 cebola roxa", "suco de 1 limão", "sal e pimenta a gosto", "folhas verdes"],
        instructions: "Corte as mangas e a cebola em cubos. Misture tudo com suco de limão, sal, pimenta e folhas verdes. Sirva fresco."
      },
      {
        name: "Omelete de Legumes",
        ingredients: ["3 ovos", "1 tomate picado", "1/2 cebola picada", "1/2 pimentão", "sal e azeite"],
        instructions: "Bata os ovos, junte os legumes picados e tempere. Cozinhe em frigideira antiaderente com azeite até firmar."
      },
      {
        name: "Macarrão com Molho de Tomate",
        ingredients: ["250g de macarrão", "molho de tomate", "2 dentes de alho", "cheiro-verde"],
        instructions: "Cozinhe o macarrão, refogue alho, adicione molho e misture. Sirva com cheiro-verde."
      },
      {
        name: "Panqueca de Frango",
        ingredients: ["massa de panqueca", "frango desfiado", "molho branco", "queijo ralado"],
        instructions: "Recheie as panquecas, enrole e coloque em assadeira. Cubra com molho e queijo e leve ao forno até gratinar."
      }
    ]
  end

end
