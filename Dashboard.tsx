import React, { useEffect, useState } from 'react';
import { motion } from 'motion/react';
import { api } from '../api';
import { Election, User } from '../types';
import { Card, Badge, Button } from '../components/ui';
import { Calendar, ChevronRight } from 'lucide-react';
import { format, parseISO } from 'date-fns';

interface DashboardProps {
  user: User;
  onSelectElection: (id: number) => void;
}

export function Dashboard({ user, onSelectElection }: DashboardProps) {
  const [elections, setElections] = useState<Election[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const loadData = async () => {
      try {
        const data = await api.getElections(user.id);
        setElections(data);
      } catch (err) {
        console.error("Failed to load elections", err);
      } finally {
        setLoading(false);
      }
    };
    loadData();
  }, [user.id]);

  if (loading) {
    return (
      <div className="flex justify-center items-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      </div>
    );
  }

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold tracking-tight text-slate-900">Elections</h2>
          <p className="text-slate-500">View and participate in active elections.</p>
        </div>
      </div>

      <div className="grid gap-4">
        {elections.map((election, index) => (
          <motion.div
            key={election.id}
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: index * 0.1 }}
          >
            <Card className="p-6 hover:border-blue-200 transition-colors cursor-pointer group" onClick={() => onSelectElection(election.id)}>
              <div className="flex items-start justify-between">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <h3 className="font-semibold text-lg text-slate-900 group-hover:text-blue-600 transition-colors">
                      {election.title}
                    </h3>
                    {election.status === 'ACTIVE' && <Badge variant="success">Active</Badge>}
                    {election.status === 'UPCOMING' && <Badge variant="warning">Upcoming</Badge>}
                    {election.status === 'COMPLETED' && <Badge>Completed</Badge>}
                    {election.hasVoted && <Badge variant="default">Voted</Badge>}
                  </div>
                  <p className="text-sm text-slate-500">{election.description}</p>
                </div>
                <ChevronRight className="text-slate-400 group-hover:text-blue-600 transition-colors" />
              </div>
              
              <div className="mt-4 flex items-center gap-4 text-sm text-slate-500">
                <div className="flex items-center gap-1.5">
                  <Calendar className="w-4 h-4" />
                  <span>Ends {format(parseISO(election.endDate), 'MMM d, yyyy')}</span>
                </div>
                <div>•</div>
                <div>{election.candidates.length} Candidates</div>
              </div>
            </Card>
          </motion.div>
        ))}
        {elections.length === 0 && (
          <div className="text-center py-12 text-slate-500 bg-white rounded-xl border border-slate-200 border-dashed">
            No elections found.
          </div>
        )}
      </div>
    </div>
  );
}
