from pathlib import Path
import pandas as pd
import seaborn as sns
import matplotlib.pyplot as plt

base = Path(__file__).parent
df = pd.read_csv(base / 'cohort_retention_table.csv')

df['cohort_months'] = pd.to_datetime(df['cohort_months'])

df = df[df['cohort_months'].between('2017-01-01', '2018-07-01')].copy()

df['cohort_months'] = df['cohort_months'].dt.strftime('%Y-%m')

df = df.set_index('cohort_months').drop(columns='m0')

print(df.shape)
print(df.head())

plt.figure(figsize=(9, 7))
sns.heatmap(df, annot=True, fmt='.2f', cmap='YlGnBu',
            cbar_kws={'label': 'Retention (%)'})
plt.title('Monthly retention by cohort (%)')
plt.xlabel('Months since first purchase')
plt.ylabel('Cohort (month of first purchase)')

output = base.parent / 'capstone-1-keterlambatan' / 'images' / 'retention_heatmap.png'
plt.savefig(output, dpi=150, bbox_inches='tight')
plt.show()