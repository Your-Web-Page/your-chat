# frozen_string_literal: true

class Custom::AiAssistant::KnowledgeSearchService
  MIN_TERM_LENGTH = 3
  MAX_TERMS = 8
  MAX_ENTRIES = 5
  MAX_ARTICLES = 3
  STOP_WORDS = %w[
    the and for you your are can how what with this that have from was were will would could please about into they them their there
    here does did not but all any our out
  ].freeze

  def initialize(account:, query:)
    @account = account
    @query = query.to_s
  end

  def perform
    terms = search_terms
    return [] if terms.empty?

    entries = match_entries(terms)
    articles = match_articles(terms)
    entries + articles
  end

  private

  def search_terms
    @query.downcase.scan(/[[:alnum:]]+/)
          .reject { |term| term.length < MIN_TERM_LENGTH || STOP_WORDS.include?(term) }
          .uniq
          .first(MAX_TERMS)
  end

  def match_entries(terms)
    table = Custom::AiAssistantKnowledgeEntry.arel_table
    condition = match_condition(table, terms, Custom::AiAssistantKnowledgeEntry)

    Custom::AiAssistantKnowledgeEntry.where(account_id: @account.id)
                                     .where(condition)
                                     .order(updated_at: :desc)
                                     .limit(MAX_ENTRIES)
                                     .map { |entry| { title: entry.title, content: entry.content } }
  end

  def match_articles(terms)
    table = Article.arel_table
    condition = match_condition(table, terms, Article)

    Article.where(account_id: @account.id, status: Article.statuses['published'])
           .where(condition)
           .order(updated_at: :desc)
           .limit(MAX_ARTICLES)
           .map { |article| { title: article.title, content: plain_text(article.content) } }
  end

  def match_condition(table, terms, model_class)
    terms.map do |term|
      pattern = "%#{model_class.sanitize_sql_like(term)}%"
      table[:title].matches(pattern).or(table[:content].matches(pattern))
    end.reduce(:or)
  end

  def plain_text(html)
    ActionController::Base.helpers.strip_tags(html.to_s)
  end
end
