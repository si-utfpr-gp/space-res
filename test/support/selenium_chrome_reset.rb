module SeleniumChromeReset
  def reset!
    # Chrome 158 rejects the wildcard origin used by Capybara's Chrome reset.
    Capybara::Selenium::Driver.instance_method(:reset!).bind_call(self)
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(SeleniumChromeReset)
