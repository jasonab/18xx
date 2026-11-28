# frozen_string_literal: true

require 'spec_helper'

module Engine
  describe Game::G18Ardennes::Game do
    let(:fixture) { JSON.parse(File.read("#{FIXTURES_DIR}/18Ardennes/18Ardennes_game_end_bank.json")) }

    context 'auto pass in the public company auction' do
      subject { Game.load(fixture, at_action: 328) }

      let(:player1) { subject.player_by_id(780) }
      let(:player2) { subject.player_by_id(1538) }
      let(:player1_programs) { subject.programmed_actions[player1] }

      def arm(indefinite: false)
        subject.process_action(Action::ProgramSharePass.new(player1, indefinite: indefinite), add_auto_actions: true)
      end

      def bid(concession, minor, price)
        subject.process_action(
          Action::Bid.new(player2, company: subject.company_by_id(concession),
                                   corporation: subject.corporation_by_id(minor), price: price),
          add_auto_actions: true,
        )
      end

      def auto_action_types
        subject.actions.last.auto_actions.map(&:type)
      end

      it 'shows the auto pass button' do
        expect(subject.round).to be_a(Game::G18Ardennes::Round::Auction)
        expect(subject.round.show_auto?).to be(true)
      end

      it 'auto-passes while still leading and keeps the program armed' do
        arm
        bid('E', '7', 0)

        expect(auto_action_types).to eq(['pass'])
        expect(subject.current_entity).to eq(player2)
        expect(player1_programs.first).to be_a(Action::ProgramSharePass)
      end

      it 'disables the program and hands control back when outbid' do
        arm
        bid('BY', '7', 10)

        expect(auto_action_types).to eq(['program_disable'])
        expect(subject.current_entity).to eq(player1)
        expect(player1_programs).to be_empty
      end

      it 'ignores an indefinite stock round pass' do
        arm(indefinite: true)
        bid('E', '7', 0)

        expect(auto_action_types).to be_empty
        expect(subject.current_entity).to eq(player1)
        expect(player1_programs.first).to be_a(Action::ProgramSharePass)
      end

      it 'drops the program before the stock round' do
        arm
        bid('E', '7', 0)
        subject.process_action(Action::Pass.new(player2), add_auto_actions: true)

        expect(subject.round).to be_stock
        expect(player1_programs).to be_empty
      end
    end
  end
end
