import { useState, useMemo } from 'react';
import { Search } from 'lucide-react';
import { Input } from '@/components/ui/input';
import { cn } from '@/lib/utils';

export function PremiumDataTable({ data = [], columns = [], searchKey = 'name', emptyMessage = 'No results found', headerActions }) {
  const [searchQuery, setSearchQuery] = useState('');

  const filteredData = useMemo(() => {
    if (!searchQuery.trim()) return data;
    const query = searchQuery.toLowerCase();
    return data.filter((item) => {
      const val = item[searchKey];
      return String(val || '').toLowerCase().includes(query);
    });
  }, [data, searchQuery, searchKey]);

  return (
    <div className="space-y-4">
      <div className="flex flex-col sm:flex-row items-center justify-between gap-4">
        <div className="relative w-full sm:max-w-md">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
          <Input
            placeholder="Search..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-9 h-10 rounded-xl bg-card border-border/50 focus:ring-1 focus:ring-brand/50"
          />
        </div>
        {headerActions && (
          <div className="flex w-full sm:w-auto shrink-0 items-center justify-end">
            {headerActions}
          </div>
        )}
      </div>

      <div className="overflow-hidden rounded-3xl border border-border/50 bg-card/50 backdrop-blur-xl shadow-sm">
        <div className="overflow-x-auto">
          <table className="min-w-full text-left border-collapse">
            <thead className="bg-secondary/30">
              <tr>
                {columns.map((column) => (
                  <th key={column.key} className="px-5 py-3.5 text-[10px] font-bold uppercase tracking-[0.2em] text-muted-foreground whitespace-nowrap">
                    {column.label}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-border/30">
              {filteredData.map((row, idx) => (
                <tr key={row.id ?? idx} className="align-top hover:bg-secondary/10 transition-colors">
                  {columns.map((column) => (
                    <td key={`${column.key}-${row.id ?? idx}`} className="px-5 py-4 text-sm text-foreground">
                      {column.render ? column.render(row) : row[column.key] ?? '—'}
                    </td>
                  ))}
                </tr>
              ))}
              {filteredData.length === 0 && (
                <tr>
                  <td colSpan={columns.length} className="px-5 py-10 text-center text-sm text-muted-foreground">
                    {emptyMessage}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
