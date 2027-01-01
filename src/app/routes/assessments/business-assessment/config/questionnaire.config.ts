import { SectionData } from '../models/assessment.model';

export type FieldType = 'text' | 'textarea' | 'number' | 'select' | 'month' | 'list' | 'table';

export interface IOption {
  value: string | number | boolean;
  label: string;
}

export interface IColumn {
  key: string;
  label: string;
  type: FieldType;
  options?: IOption[];
  min?: number;
  max?: number;
  pattern?: RegExp;
  email?: boolean;
  placeholder?: string;
  /** Calculated and shown only, never saved */
  compute?: (row: SectionData) => number | null;
  suffix?: string;
}

export interface IField extends IColumn {
  wide?: boolean;
  required?: boolean; // only checked when the section is marked complete
  columns?: IColumn[];
  rows?: number;
  defaults?: SectionData[];
  summary?: (rows: SectionData[]) => string;
}

export interface IGroup {
  title: string;
  fields: IField[];
}

export interface ISectionConfig {
  key: string;
  title: string;
  description: string;
  groups: IGroup[];
}

const YES_NO: IOption[] = [
  { value: true, label: 'Yes' },
  { value: false, label: 'No' },
];
const PERCENT = { min: 0, max: 100 };

const text = (key: string, label: string, extra: Partial<IField> = {}): IField => ({
  key,
  label,
  type: 'text',
  ...extra,
});
const area = (key: string, label: string, extra: Partial<IField> = {}): IField => ({
  key,
  label,
  type: 'textarea',
  wide: true,
  ...extra,
});
const num = (key: string, label: string, extra: Partial<IField> = {}): IField => ({
  key,
  label,
  type: 'number',
  ...extra,
});
const select = (key: string, label: string, options: IOption[], extra: Partial<IField> = {}): IField => ({
  key,
  label,
  type: 'select',
  options,
  ...extra,
});
const table = (key: string, label: string, columns: IColumn[], extra: Partial<IField> = {}): IField => ({
  key,
  label,
  type: 'table',
  wide: true,
  rows: 3,
  columns,
  ...extra,
});

const goals = (key: string, label: string): IField =>
  table(key, label, [text('goal', 'Strategic goal'), text('challenge', 'Key challenge')]);

const rating = (): IGroup => ({
  title: 'Assessor rating',
  fields: [
    select('assessor_rating', 'Rating', [
      { value: 1, label: '1 - Very weak' },
      { value: 2, label: '2 - Weak' },
      { value: 3, label: '3 - Adequate' },
      { value: 4, label: '4 - Strong' },
      { value: 5, label: '5 - Very strong' },
    ]),
    select('needs_support', 'Needs support?', YES_NO),
  ],
});

const grossProfit = (r: SectionData): number | null =>
  r['turnover'] == null || r['cost_of_sales'] == null ? null : r['turnover'] - r['cost_of_sales'];
const netProfit = (r: SectionData): number | null => {
  const gp = grossProfit(r);
  return gp == null || r['expenses'] == null ? null : gp - r['expenses'];
};
const percentOfTurnover = (value: number | null, r: SectionData): number | null =>
  value == null || !r['turnover'] ? null : (value / r['turnover']) * 100;

const thisYear = new Date().getFullYear();

export const SECTIONS: ISectionConfig[] = [
  {
    key: 'business_details',
    title: 'Business Details',
    description: 'Core company registration, contact details, and B-BBEE transformation profile.',
    groups: [
      {
        title: '',
        fields: [
          text('business_name', 'Business Name', { required: true }),
          text('business_sector', 'Business Sector'),
          text('trading_name', 'Trading Name'),
          text('registration_number', 'Registration Number'),
          text('vat_number', 'VAT Number', { placeholder: 'e.g. 4820291834' }),
          {
            key: 'business_owners',
            label: 'Business Owner/s',
            type: 'list',
            placeholder: 'Separate names with commas',
          },
          text('landline', 'Landline', { placeholder: '+27 11 000 0000' }),
          text('mobile', 'Mobile', { placeholder: '+27 82 000 0000' }),
          text('email', 'Email', { email: true, placeholder: 'info@example.co.za' }),
          text('web_address', 'Web Address', { pattern: /^https?:\/\/.+/, placeholder: 'https://example.co.za' }),
          text('physical_address', 'Physical Address', { wide: true }),
          area('core_business', 'Core Business', { placeholder: 'Describe primary commercial activities...' }),
          num('employee_count', 'Number of Employees', { min: 0, pattern: /^\d+$/ }),
          {
            key: 'operations_start_month',
            label: 'Start of Operations',
            type: 'month',
            pattern: /^\d{4}-\d{2}$/,
            placeholder: 'YYYY-MM',
          },
          text('accreditations', 'ISO / Industry Accreditation', { placeholder: 'e.g. ISO 9001, RTMS' }),
          select('bbbee_level', 'B-BBEE Status', [
            ...['1', '2', '3', '4', '5', '6', '7', '8'].map((v) => ({ value: v, label: `Level ${v}` })),
            { value: 'non_compliant', label: 'Non-compliant' },
          ]),
          select('enterprise_size', 'Enterprise Size (EME / QSE / Generic)', [
            { value: 'eme', label: 'EME (Exempt Micro Enterprise)' },
            { value: 'qse', label: 'QSE (Qualifying Small Enterprise)' },
            { value: 'generic', label: 'Generic' },
          ]),
          num('black_ownership_pct', 'Black Ownership (%)', PERCENT),
          num('black_women_ownership_pct', 'Black Women Ownership (%)', PERCENT),
          num('youth_ownership_pct', 'Youth Ownership (%)', PERCENT),
        ],
      },
    ],
  },
  {
    key: 'ownership_partnerships',
    title: 'Ownership & Partnerships',
    description: 'Company ownership and partnerships',
    groups: [
      {
        title: 'Ownership and Board',
        fields: [
          area('owners', 'Who owns the company? (fill in shareholder details)'),
          area('advisors', 'Do you have a team of advisors, e.g. a board, whether formal or informal?'),
        ],
      },
      {
        title: 'Partnerships',
        fields: [area('partnerships', 'Is the business part of any partnerships/joint ventures?')],
      },
      {
        title: 'Shareholder Details',
        fields: [
          table(
            'assessment_shareholder',
            'Shareholders',
            [
              text('name', 'Name & Surname'),
              text('id_number', 'ID Number'),
              select('race', 'Race', [
                { value: 'black', label: 'Black' },
                { value: 'white', label: 'White' },
              ]),
              select('gender', 'Gender', [
                { value: 'F', label: 'F' },
                { value: 'M', label: 'M' },
              ]),
              select('youth', 'Youth', YES_NO),
              select('plwd', 'PLwD', YES_NO),
              num('ownership_pct', '% Ownership', PERCENT),
            ],
            {
              summary: (rows) =>
                `Total ownership: ${rows.reduce((t, r) => t + (r['ownership_pct'] || 0), 0)}% (should be 100%)`,
            },
          ),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'history_vision',
    title: 'History & Vision',
    description: "Understanding the business's history and vision",
    groups: [
      {
        title: '',
        fields: [
          area('history', 'How did the business start?'),
          area('vision', 'What is your vision for the business?'),
        ],
      },
      {
        title: 'Strategic Goals and Key Challenges',
        fields: [
          goals('goals_customers', "Winning Customers' Preferences"),
          goals('goals_advantage', 'Creating sustainable competitive advantage'),
          goals('goals_financial', 'Financial Performance'),
        ],
      },
      {
        title: 'Strategy Milestones',
        fields: [
          table('milestones', 'Milestones', [
            select('period', 'Period', [
              { value: 'Near Term', label: 'Near Term (0-2 years)' },
              { value: 'Medium Term', label: 'Medium Term (2-5 years)' },
              { value: 'Long Term', label: 'Long Term (5+ years)' },
            ]),
            text('milestone', 'Milestone'),
          ]),
        ],
      },
      {
        title: 'Barriers to delivering on the milestones',
        fields: [table('barriers', 'Barriers', [text('barrier', 'Barrier')], { rows: 5 })],
      },
      rating(),
    ],
  },
  {
    key: 'industry',
    title: 'Industry',
    description: 'Understanding the industry',
    groups: [
      {
        title: 'Key Industry Value Drivers',
        fields: [
          table(
            'value_drivers',
            'Value drivers',
            [text('driver', 'Value driver'), text('comment', 'Comment/Description')],
            { rows: 5 },
          ),
        ],
      },
      {
        title: 'Industry Analysis: description and impact on organisation',
        fields: [
          area('rivalry', 'Rivalry among current players (How is the competition?)'),
          area('new_entrants', 'Threat of new entrants (How difficult is it to enter this industry?)'),
          area(
            'buyer_power',
            'Bargaining power of buyers (Do buyers determine the price of your services, or do you?)',
          ),
          area('supplier_power', 'Bargaining power of suppliers (Who determines the price, you or them?)'),
          area('substitutes', 'Threat of substitute products or services (How easily could customers replace yours?)'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'products_services',
    title: 'Products / Services',
    description: "Understanding the business's products / services",
    groups: [
      {
        title: '',
        fields: [
          area('customer_value', 'What value do you deliver to customers?'),
          area('customer_problems', "Which one of your customers' problems are you solving?"),
          table(
            'products',
            'Products and/or services which the company markets',
            [
              text('product', 'Product / service'),
              num('sales_pct', '% of total sales', PERCENT),
              text('key_customers', 'Key customers'),
              text('key_competitors', 'Key competitors'),
              select('sales_trend', 'Sales trend', [
                { value: 'increasing', label: 'Increasing' },
                { value: 'decreasing', label: 'Decreasing' },
                { value: 'static', label: 'Static' },
              ]),
              text('trend_reason', 'Reason for this'),
            ],
            {
              rows: 5,
              summary: (rows) =>
                `Total sales: ${rows.reduce((t, r) => t + (r['sales_pct'] || 0), 0)}% (should be 100%)`,
            },
          ),
        ],
      },
      { title: '5.1 Future Products and Services', fields: [area('future_products', 'Future products and services')] },
      rating(),
    ],
  },
  {
    key: 'customer_relationship',
    title: 'Customers',
    description: 'Understanding relationship to customers',
    groups: [
      {
        title: '',
        fields: [
          area('customer_satisfaction', 'How do you measure customer satisfaction?'),
          area('relationship_now', 'How is your relationship with customers now?'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'sales_marketing',
    title: 'Sales & Marketing',
    description: 'Understanding the business sales & marketing',
    groups: [
      {
        title: '',
        fields: [
          area('lead_conversion', 'How do you conclude transactions with potential leads?'),
          area('customer_growth', 'How do you grow your customer base?'),
          area('business_development', 'How much time/money do you dedicate to business development?'),
          area('customer_awareness', 'How do potential customers know about you?'),
          area('marketing_plan', 'What constitutes your marketing plan?'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'premises_assets',
    title: 'Premises & Assets',
    description: 'Understanding the business premises, equipment and assets',
    groups: [
      {
        title: '',
        fields: [
          area('operating_location', 'Where is the business operating from?'),
          select('premises_type', 'Is it an office, warehouse or at home?', [
            { value: 'office', label: 'Office' },
            { value: 'warehouse', label: 'Warehouse' },
            { value: 'home', label: 'Home' },
            { value: 'other', label: 'Other' },
          ]),
          select('premises_tenure', 'Are the premises rented or owned?', [
            { value: 'rented', label: 'Rented' },
            { value: 'owned', label: 'Owned' },
          ]),
          text('lease_period', 'If rented, how long is the lease?'),
          area('equipment_needed', 'Which equipment and assets are required to operate this business successfully?'),
          select('has_all_equipment', 'Does the company have all the equipment?', YES_NO),
          table(
            'equipment',
            'Equipment',
            [text('item', 'Equipment required?'), select('available', 'Do they have?', YES_NO)],
            {
              rows: 5,
              summary: (rows) =>
                `Missing equipment: ${rows.filter((r) => r['item'] && r['available'] === false).length}`,
            },
          ),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'operations',
    title: 'Operations',
    description: 'Understanding company operations',
    groups: [
      {
        title: '',
        fields: [
          area('business_processes', 'What are the high-level business processes that the business executes?'),
          area('processes_documented', 'Are the processes documented?'),
          area('quality_management', 'Is there a quality management system?'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'owner_hr',
    title: 'Owner & HR',
    description: 'Understanding the business owner and human resources',
    groups: [
      {
        title: 'Senior members of the company',
        fields: [
          table('senior_members', 'Who are they, and what are their qualifications and experience?', [
            text('name', 'Name & Surname'),
            text('qualifications', 'Qualifications'),
            text('experience', 'Experience'),
          ]),
        ],
      },
      {
        title: 'Employees',
        fields: [
          area('employees', 'Employees'),
          area('org_structure', 'Organisational Structure (Ask for the org structure)'),
          area('job_descriptions', 'Job Descriptions (Are these documented?)'),
          area(
            'staff_cost_benefit',
            'Staff Cost/Benefit (Are you aware of staff cost versus value? Is the company understaffed or overstaffed?)',
          ),
          area('employee_training', 'Employee Training (What is the plan for employee training?)'),
          area('employee_profile', 'Employee Profile (Typical qualifications, experience and age of staff members)'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'finances',
    title: 'Finances',
    description: "Understanding the business's finances",
    groups: [
      {
        title: '',
        fields: [
          select('afs_received', 'Annual Financial Statements received?', YES_NO),
          select('financial_position', 'How is the business doing?', [
            { value: 'break_even', label: 'Breaking even' },
            { value: 'profit', label: 'Making a profit' },
            { value: 'loss', label: 'Making a loss' },
          ]),
          area('financial_comment', 'Comment'),
        ],
      },
      {
        title: 'Basic Financial Analysis',
        fields: [
          table(
            'financials',
            'Amounts in Rand',
            [
              num('financial_year', 'Year', { min: 1900, max: 2100 }),
              num('turnover', 'Turnover', { min: 0 }),
              num('cost_of_sales', 'COS', { min: 0 }),
              num('gross_profit', 'GP', { compute: grossProfit }),
              num('gross_profit_pct', 'GP %', { compute: (r) => percentOfTurnover(grossProfit(r), r), suffix: '%' }),
              num('expenses', 'Expenses', { min: 0 }),
              num('net_profit', 'NP', { compute: netProfit }),
              num('net_profit_pct', 'NP %', { compute: (r) => percentOfTurnover(netProfit(r), r), suffix: '%' }),
            ],
            { defaults: [{ financial_year: thisYear - 1 }, { financialyear: thisYear - 2 }, { financialyear: thisYear - 3 }] },
          ),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'sponsor_relationship',
    title: 'Sponsor Relationship',
    description: 'Understanding the business relationship with the company sponsoring the programme',
    groups: [
      {
        title: '',
        fields: [
          area('sponsor_work', 'Is the business doing any work for the sponsoring company (as a supplier)?'),
          area(
            'service_users',
            'Who are the users of the service you provide? Who do you report to when you deliver the service?',
          ),
          text('main_bank', 'Which bank is your main bank?', { wide: true }),
          area('credit_facilities', 'Which credit facilities do you have?'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'legal_environment',
    title: 'Legal & Environmental',
    description: 'Understanding the legal and environmental landscape',
    groups: [
      {
        title: 'Legal Issues',
        fields: [
          area(
            'regulatory_compliance',
            'Regulatory Compliance (CIPC, SARS, COIDA, OHS, industry requirements, POPIA etc. Ask for documents)',
          ),
          area('industry_regulations', 'Industry Regulations'),
          area('legal_documents', 'Legal Documents (employee contracts, service level agreements etc.)'),
          area('ip_protection', 'Is IP Protection required?'),
          area('legal_challenges', 'Are there any legal challenges at the moment?'),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'business_risk',
    title: 'Business Risk',
    description: 'Business risk',
    groups: [
      { title: '', fields: [area('risks', 'Are there any risks that the business is concerned about?')] },
      rating(),
    ],
  },
  {
    key: 'swot_growth',
    title: 'SWOT & Growth',
    description: 'Business SWOT analysis & future growth',
    groups: [
      {
        title: '',
        fields: [
          area('strengths', 'Strengths', { wide: false }),
          area('weaknesses', 'Weaknesses', { wide: false }),
          area('opportunities', 'Opportunities', { wide: false }),
          area('threats', 'Threats', { wide: false }),
        ],
      },
      rating(),
    ],
  },
  {
    key: 'further_support',
    title: 'Further Support',
    description: 'Further support?',
    groups: [
      {
        title: '',
        fields: [
          area('credit_support', 'Does the business need support to apply for credit (overdraft, vehicle etc.)?'),
          area('growth_phase', 'Is the business going through a growth phase that we need to pay attention to?'),
        ],
      },
    ],
  },
  {
    key: 'conclusion',
    title: 'Conclusion',
    description: 'Conclusion',
    groups: [{ title: '', fields: [area('conclusion', 'Conclusion', { required: true })] }],
  },
];
