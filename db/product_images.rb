images = {
  "Nordic Sofa" => "nordic-sofa.jpg",
  "Comfort Sofa" => "comfort-sofa.jpg",
  "Dream Bed" => "dream-bed.jpg",
  "Royal Bed" => "royal-bed.jpg",
  "Loft Dining Table" => "loft-table.jpg",
  "Urban Desk" => "urban-desk.jpg",
  "Classic Chair" => "classic-chair.jpg",
  "Milano Chair" => "milano-chair.jpg",
  "Space Wardrobe" => "space-wardrobe.jpg",
  "Modern Wardrobe" => "modern-wardrobe.jpg",
  "Relax Armchair" => "relax-armchair.jpg",
  "Oslo Armchair" => "oslo-armchair.jpg"
}

images.each do |name, filename|
  product = Product.find_by!(name: name)

  path = Rails.root.join(
    "public", "images", "products", filename
  )

  unless File.exist?(path)
    puts "Missing image: #{filename}"
    next
  end

  product.update!(
    image_url: "/images/products/#{filename}"
  )

  puts "Image assigned: #{name}"
end