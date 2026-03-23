class CartsController < ApplicationController
  before_action :authenticate_user!

  def show
    load_cart_data
  end

  def add_item
    product = Product.find(params[:product_id])
    cart = current_user.cart || current_user.create_cart
    cart_item = cart.cart_items.find_or_initialize_by(product: product)
    cart_item.quantity = (cart_item.quantity || 0) + 1

    if cart_item.save
      flash[:notice] = 'Produto adicionado ao carrinho.'
    else
      flash[:alert] = 'Erro ao adicionar produto.'
    end

    load_cart_data
    respond_to do |format|
      format.html { redirect_to products_path }
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update('cart-sidebar', partial: 'carts/sidebar'),
          turbo_stream.replace('recipeModalWrapper', partial: 'carts/recipe_modal', locals: { recipe_suggestions: @recipe_suggestions })
        ]
      end
    end
  end

  def decrease_quantity
    cart = current_user.cart || current_user.create_cart
    cart_item = cart.cart_items.find_by(product_id: params[:product_id])

    if cart_item
      if cart_item.quantity > 1
        cart_item.decrement!(:quantity)
      else
        cart_item.destroy
      end
    end

    load_cart_data
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update('cart-sidebar', partial: 'carts/sidebar'),
          turbo_stream.replace('recipeModalWrapper', partial: 'carts/recipe_modal', locals: { recipe_suggestions: @recipe_suggestions })
        ]
      end
    end
  end

  def increase_quantity
    cart = current_user.cart || current_user.create_cart
    cart_item = cart.cart_items.find_or_initialize_by(product_id: params[:product_id])
    cart_item.quantity = (cart_item.quantity || 0) + 1
    cart_item.save

    load_cart_data
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update('cart-sidebar', partial: 'carts/sidebar'),
          turbo_stream.replace('recipeModalWrapper', partial: 'carts/recipe_modal', locals: { recipe_suggestions: @recipe_suggestions })
        ]
      end
    end
  end

  def remove_item
    cart = current_user.cart || current_user.create_cart
    cart_item = cart.cart_items.find_by(product_id: params[:product_id])
    cart_item&.destroy

    load_cart_data
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.update('cart-sidebar', partial: 'carts/sidebar') }
    end
  end

  def clear_cart
    cart = current_user.cart || current_user.create_cart
    cart.cart_items.destroy_all

    load_cart_data
    respond_to do |format|
      format.html { redirect_to products_path, notice: 'Carrinho limpo.' }
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update('cart-sidebar', partial: 'carts/sidebar'),
          turbo_stream.replace('recipeModalWrapper', partial: 'carts/recipe_modal', locals: { recipe_suggestions: @recipe_suggestions })
        ]
      end
    end
  end

  private

  def load_cart_data
    @cart = current_user.cart || current_user.create_cart
    @cart_items = @cart.cart_items.includes(:product)
    recommendation_service = RecommendationService.new(@cart)
    @recommendations = recommendation_service.get_recommendations
    @recipe_suggestions = recommendation_service.get_recipe_suggestion
  end
end
