module ApplicationHelper
  include Heroicon::ApplicationHelper

  def avatar_image_tag(user, size: 48, **options)
    loading = options.delete(:loading) || "lazy"
    fetchpriority = options.delete(:fetchpriority)
    
    if user.avatar.attached? && user.avatar.variable?
      variant = user.avatar_variant(size)
      variant.processed rescue nil
      image_options = {
        class: "w-full h-full object-cover #{options.delete(:class)}",
        loading: loading,
        **options
      }
      image_options[:fetchpriority] = fetchpriority if fetchpriority
      image_tag(url_for(variant), image_options)
    elsif user.avatar.attached?
      image_options = {
        class: "w-full h-full object-cover #{options.delete(:class)}",
        loading: loading,
        **options
      }
      image_options[:fetchpriority] = fetchpriority if fetchpriority
      image_tag(url_for(user.avatar), image_options)
    else
      content_tag(
        :div,
        user.username[0].upcase,
        class: "w-full h-full flex items-center justify-center text-white font-semibold #{size_class_for_avatar(size)} #{options.delete(:class)}"
      )
    end
  end

  private

  def size_class_for_avatar(size)
    case size
    when 40..47 then "text-sm"
    when 48..63 then "text-lg"
    when 64..127 then "text-2xl"
    else "text-4xl"
    end
  end
end
