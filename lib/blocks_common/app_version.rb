# frozen_string_literal: true

module BlocksCommon
  # App version value, replacing app_version.rb copies
  # (17 blocks, 7 variants). One format: major.minor.patch,
  # optional milestone and build.
  class AppVersion
    include Comparable
    attr_reader :major, :minor, :patch, :milestone, :build, :branch

    def initialize(major: 0, minor: 0, patch: 0, milestone: nil, build: nil, branch: nil)
      @major = major.to_i
      @minor = minor.to_i
      @patch = patch.to_i
      @milestone = milestone
      @build = build
      @branch = branch
    end

    def self.parse(str)
      match = str.to_s.match(/\A(\d+)\.(\d+)\.(\d+)(?:-([\w.]+))?(?:\+([\w.]+))?\z/)
      return new unless match

      new(major: match[1], minor: match[2], patch: match[3],
          milestone: match[4], build: match[5])
    end

    def to_s
      base = "#{major}.#{minor}.#{patch}"
      base += "-#{milestone}" if milestone
      base += "+#{build}" if build
      base
    end

    def <=>(other)
      [major, minor, patch] <=> [other.major, other.minor, other.patch]
    end
  end
end
