begin;
create extension if not exists vector with schema extensions;
create table public.farito_documentos (
 id bigint generated always as identity primary key,
 content text not null, metadata jsonb not null default '{}'::jsonb,
 embedding extensions.vector(1536) not null
);
alter table public.farito_documentos enable row level security;
revoke all on public.farito_documentos from public, anon, authenticated;
grant select, insert, update on public.farito_documentos to service_role;
create function public.buscar_farito(query_embedding extensions.vector(1536), match_count int default 2, filter jsonb default '{}'::jsonb)
returns table (id bigint, content text, metadata jsonb, similarity double precision)
language sql stable security invoker set search_path = '' as $$
 select d.id, d.content, d.metadata, 1 - (d.embedding operator(extensions.<=>) query_embedding)
 from public.farito_documentos d
 where d.metadata @> coalesce(filter, '{}'::jsonb)
 order by d.embedding operator(extensions.<=>) query_embedding
 limit greatest(1, least(coalesce(match_count,2),10));
$$;
revoke execute on function public.buscar_farito(extensions.vector,int,jsonb) from public, anon, authenticated;
grant execute on function public.buscar_farito(extensions.vector,int,jsonb) to service_role;
commit;