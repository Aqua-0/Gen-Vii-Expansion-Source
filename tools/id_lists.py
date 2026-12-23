"""Regenerate editing references from an extracted Ultra Moon 1.0 dump."""
import argparse
import csv
import json
from pathlib import Path

from archives import gameplay
from archives.resources import DATA, generate, unpack, decode_text_member, load


def export(dump, dest):
    dest.mkdir(parents=True, exist_ok=True)

    def write(name, header, rows):
        with (dest/(name+'.csv')).open('w', encoding='utf-8', newline='') as f:
            w = csv.writer(f, lineterminator='\n')
            w.writerow(header.split())
            w.writerows(rows)

    def merged(k):
        return generate(k, (dump/'RomFS/a'/'/'.join(k)).read_bytes())

    banks = unpack(merged('032'))
    labels = {}
    for name, bank in [('species',60),('abilities',101),('moves',118),('items',40),('types',112)]:
        labels[name] = [s.rstrip('\0') for s in decode_text_member(banks[bank]).lines]
        write(name, 'id name', enumerate(labels[name]))

    def records(k):
        return [gameplay.fields(k, raw) for raw in gameplay.split(k, merged(k))]

    personal = records('017')
    mapping = load('identity')
    names = labels['species']
    lookup = {i:(i,0) for i in range(len(names))}
    for i, row in enumerate(personal[:len(names)]):
        if row['form_index']:
            for form in range(1, row['form_count']):
                idx = row['form_index']+form-1
                if idx < len(mapping):
                    lookup[idx] = (i,form)
    def personal_rows():
        for i, row in enumerate(personal):
            species, form = lookup.get(i,(None,None))
            yield (i,species,names[species] if species is not None else '',form,mapping[i],
                   row['ability1'],row['ability2'],row['hidden_ability'])
    write('personal','index species name form retail_index ability1 ability2 hidden_ability',personal_rows())
    moves = labels['moves']
    write('teaching','group slot move name byte bit',
          ((key,i,m,moves[m],40+base+i//8,i%8) for key,base,ids in gameplay.teaching()
           for i,m in enumerate(ids)))
    definitions = records('011')
    write('move_fields','move name '+' '.join(definitions[0]),
          ((i,moves[i],*d.values()) for i,d in enumerate(definitions)))
    items = records('019')
    pockets = [gameplay.split(k,merged(k)) for k in ('020','103')]
    write('item_fields','item name battle_bag field_bag price '+' '.join(f'p{i}' for i in range(34)),
          ((i,labels['items'][i],pockets[0][i],pockets[1][i],v['price'],*v['parameters'])
           for i,v in enumerate(items)))
    for kind, key in [('014','evolutions'),('015','transformations')]:
        header = 'method argument destination form level' if kind=='014' else 'form method argument reserved'
        write(key,'personal_index '+header, ((i,*route) for i,row in enumerate(records(kind)) for route in row['routes']))
    def examples():
        for k in ['quality','target','inflict','effect_sequence','stat1','inflict_count','z_effect','refresh']:
            groups = {}
            for i, row in enumerate(definitions):
                value = (row['field32'] >> (8 if k=='z_effect' else 16)) & 255 if k in ('z_effect','refresh') else row[k]
                groups.setdefault(value,[]).append(moves[i])
            for value, group in sorted(groups.items()):
                yield k, value, len(group), ' / '.join(group[:6])
    write('move_values','field value count examples', examples())
    write('move_bits','bit mask examples', ((i,1<<i,' / '.join([moves[j] for j,d in enumerate(definitions)
          if d['flags'] & (1<<i)][:8])) for i in range(32)))
    commands = json.loads((DATA.parent/'tools/sequence_codec/USUMCommandReference.json').read_text(encoding='utf-8'))['commandInfo']
    write('commands','commandID name parameter_bytes parameters',
          ((c['commandID'],c['commandNames'][0],c['totalParamBytes'],
            ', '.join(p['paramNames'][0]+' '+p.get('valueType','unknown') for p in c['paramList'])) for c in commands))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('dump',type=Path)
    parser.add_argument('--out',type=Path,default=DATA.parent/'docs/ids')
    args = parser.parse_args()
    export(args.dump,args.out)
