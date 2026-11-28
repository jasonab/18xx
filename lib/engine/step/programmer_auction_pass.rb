# frozen_string_literal: true

require_relative 'programmer'

module Engine
  module Step
    module ProgrammerAuctionPass
      include Programmer

      def auto_actions(entity)
        programmed_auto_actions(entity)
      end

      def activate_program_share_pass(entity, program)
        return unless actions(entity).include?('pass')
        return [Action::Pass.new(entity)] if program.unconditional

        outbid_on = companies_led_when_armed(entity, program).reject { |company| highest_bid(company)&.entity == entity }
        return [Action::Pass.new(entity)] if outbid_on.empty?

        [Action::ProgramDisable.new(entity, reason: "#{entity.name} was outbid on #{outbid_on.map(&:name).join(', ')}")]
      end

      def companies_led_when_armed(entity, program)
        round_start = @game.round_history.last || 0
        leader_by_company = {}
        @game.actions.each do |action|
          break if action >= program
          next if action.id < round_start

          [action, *action.auto_actions].each do |a|
            leader_by_company[bid_target(a)] = a.entity if a.is_a?(Action::Bid)
          end
        end
        leader_by_company.select { |_company, leader| leader == entity }.keys
      end
    end
  end
end
