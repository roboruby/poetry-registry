# frozen_string_literal: true

module Community
  module ManifestInstagramPost
    # Style dictionary for the Instagram post card. The story ring keeps
    # Instagram's own purple, red and orange gradient.
    class Style < Poetry::Core::Style
      base "w-full min-w-0 max-w-md shrink-0 overflow-hidden rounded-xl border bg-card text-card-foreground"

      element :header, "flex items-center justify-between p-3"
      element :who, "flex items-center gap-2"
      element :ring, "size-8 rounded-full bg-gradient-to-br from-[#833AB4] via-[#FD1D1D] to-[#F77737] p-0.5"
      element :avatar, "flex size-full items-center justify-center overflow-hidden rounded-full bg-card text-xs font-semibold"
      element :avatar_img, "size-full object-cover"
      element :name_row, "flex items-center gap-1"
      element :name, "text-sm font-semibold"
      element :verified, "size-3.5 text-chart-3"
      element :menu_button, "size-auto p-0 text-foreground hover:bg-transparent hover:text-muted-foreground"
      element :media, "aspect-square bg-muted"
      element :photo, "size-full object-cover"
      element :body, "space-y-2 p-3"
      element :actions, "flex items-center justify-between"
      element :group, "flex items-center gap-4"
      element :action, "size-auto p-0 hover:bg-transparent hover:text-muted-foreground"
      element :likes, "text-sm font-semibold"
      element :caption, "text-sm"
      element :strong, "font-semibold"
      element :time, "text-xs text-muted-foreground"
    end
  end
end
