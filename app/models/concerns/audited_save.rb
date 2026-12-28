# Saves a record from the administrative area together with its audit record: <model>_created or
# <model>_updated. Saving without changes records nothing.
module AuditedSave
  extend ActiveSupport::Concern

  def save_audited(author:)
    action = "#{model_name.element}_#{new_record? ? "created" : "updated"}"

    transaction do
      save(context: :registration).tap { |saved| AuditLog.record!(action, self, author: author) if saved && saved_changes? }
    end
  end
end
