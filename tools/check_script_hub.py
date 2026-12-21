import argparse
import concurrent.futures
import json
import subprocess
import tempfile
import urllib.request
from pathlib import Path
from build_split_na import tokenize


def section(text, first, last):
    return text[text.index(first):text.index(last)]


def literal(value):
    if value is None:
        return 'nil'
    if isinstance(value, bool):
        return 'true' if value else 'false'
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, list):
        return '{' + ','.join(literal(item) for item in value) + '}'
    return '{' + ','.join('[' + literal(key) + ']=' + literal(item) for key, item in value.items()) + '}'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--runtime', required=True)
    parser.add_argument('--live', action='store_true')
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    first = (root / 'NA-split/common/part-019.lua').read_text(encoding='utf-8')
    second = (root / 'NA-split/common/part-020.lua').read_text(encoding='utf-8')
    code = '''
NAmanage = { ScriptHub = { engine = 'ScriptBlox', filterMode = 'all' } }
Services = { HttpService = { UrlEncode = function(_, value)
    return (value:gsub('[^%w%-_%.~]', function(c) return string.format('%%%02X', string.byte(c)) end))
end } }
Format, Sub, Lower, GSub, Match, Find, Insert = string.format, string.sub, string.lower, string.gsub, string.match, string.find, table.insert
'''
    for start, end in [
        ('NAmanage.ScriptHub_RequiresKey =', 'NAmanage.ScriptHub_GetSourceInfo ='),
        ('NAmanage.ScriptHub_GetSourceInfo =', 'NAmanage.ScriptHub_ResolveSource ='),
        ('NAmanage.ScriptHub_IsUniversal =', 'NAmanage.ScriptHub_NormalizeGameName ='),
        ('NAmanage.ScriptHub_NormalizeImageURL =', 'NAmanage.ScriptHub_BuildPlaceThumbnail ='),
    ]:
        code += section(first, start, end)
    code += section(second, 'NAmanage.ScriptHub_CleanText =', 'NAmanage.ScriptHub_AddSearchOptions =')
    code += section(second, 'NAmanage.ScriptHub_RequestPage =', 'NAmanage.ScriptHub_Init =')
    code += '''
local count = 0
local function check(value, message)
    assert(value, message)
    count += 1
end
local hub = NAmanage.ScriptHub
local parse = NAmanage.ScriptHub_ParseResponse
local rows, pages, page, known = parse({result={scripts={{title='SB',script='return 1'}},totalPages=3758,nextPage=2}}, 1, 'ScriptBlox')
check(#rows == 1 and pages == 3758 and known, 'ScriptBlox pagination was truncated')
local item = {title='New API',isKeySystem=true,isMobileReady=false,isPaid=true,imageUrl='/new.webp',game={title='Game',placeId='123'},creator={username='dev',isVerified=true},rawScript='https://rscripts.net/raw/test.txt'}
rows, pages, page = parse({data={item},meta={page=2,totalPages=71}}, 2, 'RScripts')
check(#rows == 1 and pages == 71 and page == 2, 'RScripts v1 list')
check(NAmanage.ScriptHub_RequiresKey(rows[1]) and rows[1].mobileReady == false and rows[1].paid, 'RScripts v1 flags')
check(rows[1].author.verified and rows[1].game.name == 'Game', 'RScripts creator/game fields')
check(NAmanage.ScriptHub_ResolveImageURL(rows[1]) == 'https://rscripts.net/new.webp', 'Image URL must retain its original provider')
hub.engine = 'RScripts'
check(NAmanage.ScriptHub_ResolveImageURL(rows[1]) == 'https://rscripts.net/new.webp', 'RScripts new image field')
rows, pages = parse({data={scripts={item}},meta={pagination={scripts={totalPages=26,page=1}}}}, 1, 'RScripts')
check(#rows == 1 and pages == 26, 'RScripts v1 search envelope')
rows, pages = parse({scripts={item},info={currentPage=1,maxPages=2681}}, 1, 'RScripts')
check(#rows == 1 and pages == 2681, 'RScripts public API compatibility')
rows, pages, page, known = parse({data={{title='Hax',links={raw='https://haxhell.com/api/raw/test'}}},pagination={page=3,hasMore=true}}, 3, 'HaxHell')
check(pages == 4 and page == 3 and not known, 'HaxHell unknown totals with next page')
rows, pages, page, known = parse({data={},pagination={page=4,hasMore=false}}, 4, 'HaxHell')
check(pages == 4 and not known and #rows == 0, 'HaxHell final search page')
local multi = {id='parent',title='Bundle',hasMultipleScripts=true,script='return 0',variants={{name='Normal',script='return 1'},{name='Terrain',rawScriptUrl='https://robloxscripts.com/raw/test?i=2'}}}
rows = parse({data={multi},pagination={page=1,pages=2}}, 1, 'RobloxScripts')
check(#rows == 2 and rows[1].id ~= rows[2].id, 'Variants must have independent save identities')
local source, isUrl = NAmanage.ScriptHub_GetSourceInfo(rows[2])
check(source == 'https://robloxscripts.com/raw/test?i=2' and isUrl, 'Variant raw source fallback')
source, isUrl = NAmanage.ScriptHub_GetSourceInfo({naProvider='ScriptBlox',script='',rawScriptUrl='https://example.com/test.lua'})
check(source == 'https://example.com/test.lua' and isUrl, 'Empty source must not hide raw URL')
hub.rsKey = 'test-session-key'
check(NAmanage.ScriptHub_RequestHeaders('RScripts').Authorization == 'Bearer test-session-key', 'RScripts authentication')
check(NAmanage.ScriptHub_RequestHeaders('RoScripts').Authorization == nil, 'API key leaked to another provider')
local url = NAmanage.ScriptHub_BuildURL('hello world', 999, 'RScripts')
check(url:find('api.rscripts.net/v1/scripts',1,true) and url:find('page=200',1,true) and not url:find('test-session-key',1,true), 'Authenticated URL and page bounds')
hub.rsKey = nil
check(NAmanage.ScriptHub_BuildURL('',1,'RScripts'):find('api/v2/scripts',1,true), 'Public RScripts must work without a key')
hub.filterMode = 'keyless'
check(NAmanage.ScriptHub_BuildURL('',1,'RoScripts'):find('&key=0',1,true), 'RoScripts documented boolean parameter')
check(NAmanage.ScriptHub_BuildURL('',1,'HaxHell'):find('&keySystem=false',1,true), 'HaxHell key filter')
hub.filterMode = 'all'
check(NAmanage.ScriptHub_CleanText('<p>Hello&nbsp;&amp; world</p>') == 'Hello & world', 'HTML descriptions')
local row = NAmanage.ScriptHub_NormalizeEntry({title='Test',universal=true,owner={username='owner',verified=true}}, 'RoScripts')
check(NAmanage.ScriptHub_IsUniversal(row) and row.author.verified, 'RoScripts scope and creator')
local search = NAmanage.ScriptHub_MakeSearch
local passes = NAmanage.ScriptHub_PassesSearch
local exactGame = search('  natural   disaster SURVIVAL  ', {mode='game'})
check(passes(NAmanage.ScriptHub_NormalizeEntry({title='Hub',game={title='Natural Disaster Survival'}}, 'RScripts'), exactGame), 'Exact game uses the full game name')
check(not passes({title='Natural Disaster Survival',gameName='Another Game'}, exactGame), 'Exact game ignores script titles')
check(not passes({gameName='Natural Disaster Survival 2'}, exactGame), 'Exact game excludes similar names')
check(not passes({isUniversal=true,gameName='Natural Disaster Survival'}, exactGame), 'Exact game excludes universal listings')
check(passes({game={name='DOORS 👁',slug='doors'}}, search('Doors', {mode='game'})), 'Exact game accepts the game slug')
check(passes({title='Night-Mode!'}, search(' night-mode! ', {mode='script'})), 'Exact script normalizes casing and whitespace')
check(not passes({title='Night-Mode'}, search('Night-Mode!', {mode='script'})), 'Exact script preserves punctuation')
check(not passes({title='Different',game={displayName='Night-Mode!'}}, search('Night-Mode!', {mode='script'})), 'Exact script ignores game titles')
check(passes({title='Bundle · Terrain',naListingTitle='Bundle'}, search('Bundle', {mode='script'})), 'Exact script matches the original listing title for variants')
local terms = search('', {include='  auto farm, C++ ,',exclude='paid access, KEY REQUIRED'})
check(passes({title='Auto  Farm'}, terms), 'Include accepts a phrase with normalized spaces')
check(passes({description='Written in C++'}, terms), 'Include accepts any literal term in the description')
check(not passes({title='C++ Hub',description='PAID ACCESS'}, terms), 'Exclude wins when both lists match')
check(not passes({title='Simple Hub'}, terms), 'Include requires at least one term')
check(NAmanage.ScriptHub_PassesFilter({title='Free'}, 'keyless', true), 'Free keyless rows remain visible')
check(not NAmanage.ScriptHub_PassesFilter({accessType='PAID'}, 'all', true), 'Paid access metadata is filtered')
check(not NAmanage.ScriptHub_PassesFilter({naProvider='HaxHell',flags={keySystem=true}}, 'keyless', true), 'Keyless filter combines with Hide paid')
check(passes({}, search('', {mode='script',include=' , '})), 'Blank search keeps browsing available')

local pagesByUrl = {
    ['1']={result={scripts={{title='Disaster',game={name='Other Game'}}},totalPages=2}},
    ['2']={result={scripts={{title='Local Test',game={name='Disaster'}}},totalPages=2}},
}
local requests = 0
local hydrated = {}
hub.tabMode, hub.engine, hub.filterMode, hub.fetchToken = 'public', 'ScriptBlox', 'all', 0
hub.searchOpts = {mode='game',include='',exclude='',hidePaid=false}
Color3 = {fromRGB=function() end}
SpawnCall = function(fn) fn() end
Services.HttpService.JSONDecode = function(_, body) return pagesByUrl[body] end
NAmanage.HttpGet = function(url)
    requests += 1
    return true, url:match('[?&]page=(%d+)')
end
NAmanage.ScriptHub_ClearImageCache = function() end
NAmanage.ScriptHub_Message = function() end
NAmanage.ScriptHub_UpdateControls = function() end
NAmanage.ScriptHub_Render = function() end
NAmanage.ScriptHub_HydratePlaceIds = function(entries)
    hydrated = entries
    return true
end
check(NAmanage.ScriptHub_Fetch('Disaster', 1) and #hub.entries == 0 and hub.totalPages == 2 and hub.loaded, 'Filtered first page keeps provider pagination')
check(#hydrated == 0, 'Hidden results do not trigger place lookups')
NAmanage.ScriptHub_RequestPage(2)
check(requests == 2 and hub.page == 2 and #hub.entries == 1 and #hydrated == 1, 'Next works after an empty filtered page')
'''
    if args.live:
        urls = {
            'ScriptBlox': 'https://scriptblox.com/api/script/fetch?page=1&max=2&sortBy=updatedAt&order=desc',
            'RobloxScripts': 'https://robloxscripts.com/api/v1/scripts?page=1&limit=2&sort=newest',
            'RoScripts': 'https://api.roscripts.io/v1/scripts?page=1&max=2&sortBy=updatedAt&order=desc',
            'RScripts': 'https://rscripts.net/api/v2/scripts?page=1&orderBy=date&sort=desc',
            'HaxHell': 'https://haxhell.com/api/v1/scripts?page=1&limit=2&sort=latest',
        }
        def fetch(item):
            name, url = item
            request = urllib.request.Request(url, headers={'Accept': 'application/json', 'User-Agent': 'NamelessAdmin-ScriptHub/1.0'})
            with urllib.request.urlopen(request, timeout=25) as response:
                return name, json.load(response)
        with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
            for name, payload in pool.map(fetch, urls.items()):
                code += '\nhub.engine = ' + literal(name) + '\nrows, pages = parse(' + literal(payload) + ',1,hub.engine)\n'
                code += "check(#rows > 0 and pages >= 1, hub.engine..' live response')\n"
                code += "for _, row in rows do local src = NAmanage.ScriptHub_GetSourceInfo(row) check(src ~= '', hub.engine..' missing source') end\n"
                code += "print(hub.engine..': '..tostring(#rows)..' live entries parsed')\n"
    code += "\nprint(tostring(count)..' Script Hub checks passed')\n"
    lines = code.splitlines()
    for token in reversed(tokenize(lines)):
        if token.value == 'const':
            line = lines[token.line - 1]
            at = token.column - 1
            lines[token.line - 1] = line[:at] + 'local' + line[at + 5:]
    with tempfile.TemporaryDirectory(prefix='na-hub-test-') as folder:
        path = Path(folder) / 'test.luau'
        path.write_text('\n'.join(lines) + '\n', encoding='utf-8')
        result = subprocess.run([args.runtime, str(path)], text=True, encoding='utf-8', capture_output=True)
        print(result.stdout, end='')
        if result.returncode:
            raise RuntimeError(result.stderr)


if __name__ == '__main__':
    main()
