module Payments
  class BaseAdapter
    def charge(amount:, currency:, source:, description: nil)
      raise NotImplementedError, "#{self.class}#charge must be implemented"
    end

    def refund(provider_charge_id:, amount: nil)
      raise NotImplementedError, "#{self.class}#refund must be implemented"
    end

    def name
      self.class.name.demodulize.underscore.delete_suffix("_adapter")
    end

    private

    def validate_amount!(amount)
      raise ArgumentError, "Amount must be positive" unless amount.to_i.positive?
    end

    def validate_currency!(currency)
      raise ArgumentError, "Currency is required" if currency.blank?
    end
  end
end
