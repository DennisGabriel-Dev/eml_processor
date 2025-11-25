class CleanupProcessingLogsJob < ApplicationJob
  queue_as :default

  # Limpa logs de processamento mais antigos que o período configurado
  # Por padrão, mantém logs dos últimos 30 dias
  def perform(days_to_keep = 30)
    cutoff_date = days_to_keep.days.ago

    deleted_count = ProcessingLog.where("created_at < ?", cutoff_date).delete_all

    Rails.logger.info "CleanupProcessingLogsJob: Removidos #{deleted_count} logs de processamento anteriores a #{cutoff_date}"

    deleted_count
  end
end
