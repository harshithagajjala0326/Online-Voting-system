import React, { useEffect, useState } from 'react';
import { motion } from 'motion/react';
import { api } from '../api';
import { Election, User } from '../types';
import { Card, Badge, Button } from '../components/ui';
import { ArrowLeft, CheckCircle2, User as UserIcon, BarChart3 } from 'lucide-react';
import { format, parseISO } from 'date-fns';

interface ElectionViewProps {
  user: User;
  electionId: number;
  onBack: () => void;
}

export function ElectionView({ user, electionId, onBack }: ElectionViewProps) {
  const [election, setElection] = useState<Election | null>(null);
  const [loading, setLoading] = useState(true);
  const [selectedCandidate, setSelectedCandidate] = useState<number | null>(null);
  const [voting, setVoting] = useState(false);
  const [error, setError] = useState('');

  const loadData = async () => {
    try {
      setLoading(true);
      const data = await api.getElection(electionId, user.id);
      setElection(data);
    } catch (err) {
      console.error(err);
      setError('Failed to load election details.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, [electionId, user.id]);

  const handleVote = async () => {
    if (!selectedCandidate) return;
    try {
      setVoting(true);
      setError('');
      await api.vote(electionId, selectedCandidate, user.id);
      await loadData(); // Reload to show updated state
    } catch (err: any) {
      setError(err.message || 'Failed to submit vote.');
    } finally {
      setVoting(false);
    }
  };

  if (loading || !election) {
    return (
      <div className="flex justify-center items-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      </div>
    );
  }

  const totalVotes = election.candidates.reduce((sum, c) => sum + (c.voteCount || 0), 0);

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      <button 
        onClick={onBack}
        className="flex items-center text-sm font-medium text-slate-500 hover:text-slate-900 transition-colors"
      >
        <ArrowLeft className="w-4 h-4 mr-1" /> Back to Dashboard
      </button>

      <div className="bg-white rounded-xl p-6 border border-slate-200 shadow-sm">
        <div className="flex items-start justify-between">
          <div>
            <h1 className="text-2xl font-bold text-slate-900">{election.title}</h1>
            <p className="text-slate-500 mt-1">{election.description}</p>
          </div>
          {election.status === 'ACTIVE' && <Badge variant="success">Active</Badge>}
          {election.status === 'COMPLETED' && <Badge>Completed</Badge>}
        </div>
        <div className="mt-4 flex gap-4 text-sm text-slate-500 border-t border-slate-100 pt-4">
          <span>Starts: {format(parseISO(election.startDate), 'PPP')}</span>
          <span>•</span>
          <span>Ends: {format(parseISO(election.endDate), 'PPP')}</span>
        </div>
      </div>

      {error && (
        <div className="p-4 bg-red-50 text-red-700 rounded-xl border border-red-100">
          {error}
        </div>
      )}

      {election.hasVoted && election.status === 'ACTIVE' && (
        <div className="p-4 bg-green-50 text-green-800 rounded-xl border border-green-100 flex items-center gap-3">
          <CheckCircle2 className="w-5 h-5 text-green-600" />
          <p className="font-medium">Your vote has been securely recorded. Results will be visible once the election concludes.</p>
        </div>
      )}

      <div>
        <h2 className="text-lg font-semibold text-slate-900 mb-4 flex items-center gap-2">
          {election.status === 'COMPLETED' ? <BarChart3 className="w-5 h-5 text-slate-500"/> : <UserIcon className="w-5 h-5 text-slate-500"/>}
          {election.status === 'COMPLETED' ? 'Election Results' : 'Candidates'}
        </h2>
        
        <div className="grid gap-4 md:grid-cols-2">
          {election.candidates.map((candidate) => {
            const isSelected = selectedCandidate === candidate.id;
            const percentage = totalVotes > 0 ? Math.round(((candidate.voteCount || 0) / totalVotes) * 100) : 0;
            
            return (
              <Card 
                key={candidate.id}
                className={`p-5 transition-all ${
                  !election.hasVoted && election.status === 'ACTIVE'
                    ? 'cursor-pointer hover:border-blue-400' 
                    : ''
                } ${isSelected ? 'ring-2 ring-blue-600 border-transparent bg-blue-50/30' : ''}`}
                onClick={() => {
                  if (!election.hasVoted && election.status === 'ACTIVE') {
                    setSelectedCandidate(candidate.id);
                  }
                }}
              >
                <div className="flex justify-between items-start mb-2">
                  <h3 className="font-semibold text-slate-900 text-lg">{candidate.name}</h3>
                  {election.status === 'COMPLETED' && (
                    <Badge variant="default">{candidate.voteCount} votes</Badge>
                  )}
                </div>
                <p className="text-slate-500 text-sm mb-4 min-h-[40px]">{candidate.description}</p>
                
                {election.status === 'COMPLETED' && (
                  <div className="mt-4">
                    <div className="flex justify-between text-xs font-medium text-slate-500 mb-1">
                      <span>Share of total votes</span>
                      <span>{percentage}%</span>
                    </div>
                    <div className="w-full bg-slate-100 rounded-full h-2.5 overflow-hidden">
                      <motion.div 
                        initial={{ width: 0 }}
                        animate={{ width: `${percentage}%` }}
                        transition={{ duration: 1, ease: "easeOut" }}
                        className="bg-blue-600 h-2.5 rounded-full"
                      />
                    </div>
                  </div>
                )}
              </Card>
            );
          })}
        </div>
      </div>

      {!election.hasVoted && election.status === 'ACTIVE' && (
        <div className="sticky bottom-6 flex justify-end mt-8">
          <Card className="p-4 w-full flex items-center justify-between shadow-lg border-blue-100 bg-white/80 backdrop-blur-md">
            <div>
              <p className="text-sm font-medium text-slate-900">
                {selectedCandidate ? 'Candidate selected' : 'Please select a candidate to vote.'}
              </p>
              <p className="text-xs text-slate-500">You can only vote once per election.</p>
            </div>
            <Button 
              onClick={handleVote} 
              disabled={!selectedCandidate || voting}
              className="min-w-[120px]"
            >
              {voting ? 'Submitting...' : 'Cast Vote'}
            </Button>
          </Card>
        </div>
      )}
    </div>
  );
}
