require_relative 'helper'

describe 'cli' do
  it 'prints a help message' do
    stdout = cli '--help'
    expect(stdout.first).to include 'interms - switch between multiple interactive PTY sessions'
  end

  it 'documents the shell default and create-shell shortcut' do
    help, = cli '--help'
    expect(help).to include 'default: $SHELL, or /bin/sh'
    expect(help).to include 'c     Add a new shell session'
  end

  it 'prints the version' do
    stdout = cli '--version'
    expect(stdout.first.strip).to eq '0.1.0'
  end
end
