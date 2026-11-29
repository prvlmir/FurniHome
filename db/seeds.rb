# ==========================================
# FurniHome - Database Seeds
# ==========================================

categories = {}

category_names = {
  "Дивани" => "Sofas",
  "Ліжка" => "Beds",
  "Столи" => "Tables",
  "Стільці" => "Chairs",
  "Шафи" => "Wardrobes",
  "Крісла" => "Armchairs"
}

# Create furniture categories

category_names.each do |old_name, name|
  category = Category.find_by(name: old_name) ||
             Category.find_or_initialize_by(name: name)

  category.update!(name: name)

  categories[name] = category
end

# Furniture collection

products = [
  [
    "Sofas", "Диван Nordic", "Nordic Sofa",
    "Modern three-seater sofa inspired by Scandinavian design.",
    18999, 8, "nordic-sofa.jpg"
  ],

  [
    "Sofas", "Диван Comfort", "Comfort Sofa",
    "Comfortable convertible sofa for your living room.",
    24500, 5, "comfort-sofa.jpg"
  ],

  [
    "Beds", "Ліжко Dream", "Dream Bed",
    "Elegant double bed with a soft upholstered headboard.",
    15999, 7, "dream-bed.jpg"
  ],

  [
    "Beds", "Ліжко Royal", "Royal Bed",
    "Premium double bed with a luxurious modern design.",
    22999, 4, "royal-bed.jpg"
  ],

  [
    "Tables", "Стіл Loft", "Loft Dining Table",
    "Industrial-style dining table with a wooden tabletop.",
    7499, 12, "loft-table.jpg"
  ],

  [
    "Tables", "Стіл Urban", "Urban Desk",
    "Minimalist writing desk designed for your workspace.",
    5999, 10, "urban-desk.jpg"
  ],

  [
    "Chairs", "Стілець Classic", "Classic Chair",
    "Comfortable dining chair made from natural wood.",
    2499, 24, "classic-chair.jpg"
  ],

  [
    "Chairs", "Стілець Milano", "Milano Chair",
    "Stylish chair with premium soft upholstery.",
    3299, 18, "milano-chair.jpg"
  ],

  [
    "Wardrobes", "Шафа Space", "Space Wardrobe",
    "Spacious three-door wardrobe with practical storage.",
    13999, 6, "space-wardrobe.jpg"
  ],

  [
    "Wardrobes", "Шафа Modern", "Modern Wardrobe",
    "Minimalist sliding-door wardrobe for modern interiors.",
    19999, 3, "modern-wardrobe.jpg"
  ],

  [
    "Armchairs", "Крісло Relax", "Relax Armchair",
    "Comfortable armchair designed for everyday relaxation.",
    8499, 9, "relax-armchair.jpg"
  ],

  [
    "Armchairs", "Крісло Oslo", "Oslo Armchair",
    "Designer armchair inspired by Scandinavian interiors.",
    10999, 5, "oslo-armchair.jpg"
  ]
]

# Create products without overwriting existing data

products.each do |category, old_name, name, description, price, stock, image|

  product = categories[category].products.find_by(name: old_name) ||
            categories[category].products.find_or_initialize_by(name: name)

  if product.new_record?

    product.assign_attributes(
      name: name,
      description: description,
      price: price,
      stock: stock,
      image_url: "/images/products/#{image}"
    )

    product.save!

    puts "Created: #{name}"

  else

    puts "Already exists: #{name}"

  end
end

# Database summary

puts ""
puts "=========================================="
puts "FurniHome database seeding completed!"
puts "=========================================="
puts "Categories: #{Category.count}"
puts "Products: #{Product.count}"
puts "=========================================="