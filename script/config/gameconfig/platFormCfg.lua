platFormCfg={}

--不同平台的个性化语言
--"0":appstore  "1":快用  "2":yeahmobi "googleplay":google  "qihoo":360 "memoriki":memoriki
if G_curPlatName()=="0" then
    platFormCfg.gameName={["tw"]="超級艦隊",["cn"]="超级舰队"}
    platFormCfg.contactUsInfo={tw="邮箱:tank@raysns.com"}
    platFormCfg.feedTitle="超级舰队"
    platFormCfg.serverDesc_CN15010="15010-装甲雄心"
    platFormCfg.serverDesc_CN15009="15009-装甲雄心"
    platFormCfg.serverDesc_CN15008="15008-装甲雄心"
    platFormCfg.serverDesc_CN15007="15007-装甲雄心"
    platFormCfg.serverDesc_CN15006="15006-装甲雄心"
    platFormCfg.serverDesc_CN15005="15005-装甲雄心"
    platFormCfg.serverDesc_CN15004="15004-装甲雄心"
    platFormCfg.serverDesc_CN15003="15003-装甲雄心"
    platFormCfg.serverDesc_CN15002="15002-装甲雄心"
    platFormCfg.serverDesc_CN15001="15001-装甲雄心"
elseif G_curPlatName()=="9001001" or G_curPlatName()=="9001002" or G_curPlatName()=="9001003" then
    platFormCfg.gameName="超级舰队"
platFormCfg.contactUsInfo="3K玩游戏客服（QQ公众号）：800020964\n客服电话：4008220092转7\n玩家交流群：142129741\n账号客服（QQ公众号）：4008220092\n提醒：客服咨询及问题处理无需您支付任何费用，请您仔细辨别，谨防上当受骗"
    platFormCfg.serverDesc_CN001="S01-决战大洋"
    platFormCfg.serverDesc_CN002="S02-皇家海军"
    platFormCfg.serverDesc_CN003="S03-特混舰队"
    platFormCfg.serverDesc_CN004="S04-巴马运河"
    platFormCfg.serverDesc_CN005="S05-蓝海舰队"
    platFormCfg.serverDesc_CN006="S06-远洋舰队"
    platFormCfg.serverDesc_CN007="S07-移动国土"
    platFormCfg.serverDesc_CN008="S08-加勒比海"
    platFormCfg.serverDesc_CN009="S09-圣克鲁斯"
    platFormCfg.serverDesc_CN010="S10-北极舰队"
    platFormCfg.serverDesc_CN011="S11-吕特晏斯"
    platFormCfg.serverDesc_CN012="S12-公海舰队"
    platFormCfg.serverDesc_CN013="S13-对马海峡"
    platFormCfg.serverDesc_CN014="S14-海洋争霸"
    platFormCfg.serverDesc_CN015="S15-蓝海舰队"
    platFormCfg.serverDesc_CN016="S16-苏士运河"
    platFormCfg.serverDesc_CN017="S17-圣舰出击"
    platFormCfg.serverDesc_CN018="S18-珍珠港战"
    platFormCfg.serverDesc_CN019="S19-莱特湾岛"
    platFormCfg.serverDesc_CN020="S20-珊瑚海战"
elseif G_curPlatName()=="9002001" or G_curPlatName()=="9002002" or G_curPlatName()=="9002004" then
    platFormCfg.gameName="超级舰队"
    platFormCfg.contactUsInfo="3K玩游戏客服（QQ公众号）：800020964\n客服电话：4008220092转7\n玩家交流群：142129741\n账号客服（QQ公众号）：4008220092\n提醒：客服咨询及问题处理无需您支付任何费用，请您仔细辨别，谨防上当受骗"
    platFormCfg.serverDesc_CN001="S01-扬帆起航"
    platFormCfg.serverDesc_CN002="S02-公海舰队"
    platFormCfg.serverDesc_CN003="S03-钢铁舰队"
    platFormCfg.serverDesc_CN004="S04-舰队司令"
    platFormCfg.serverDesc_CN005="S05-大炮巨舰"
    platFormCfg.serverDesc_CN006="S06-巨舰主义"
    platFormCfg.serverDesc_CN007="S07-王牌舰队"
    platFormCfg.serverDesc_CN008="S08-特混舰队"
    platFormCfg.serverDesc_CN009="S09-大洋海军"
    platFormCfg.serverDesc_CN010="S10-怒海争锋"
    platFormCfg.serverDesc_CN011="S11-巴拿马运河"
    platFormCfg.serverDesc_CN012="S12-对马海峡"
    platFormCfg.serverDesc_CN013="S13-蓝海舰队"
    platFormCfg.serverDesc_CN014="S14-圣舰出击"
    platFormCfg.serverDesc_CN015="S15-珊瑚海"
    platFormCfg.serverDesc_CN016="S16-莱特湾"
    platFormCfg.serverDesc_CN017="S17-苏伊士运河"
    platFormCfg.serverDesc_CN018="S18-称霸大洋"
    platFormCfg.serverDesc_CN019="S19-舰队出击"
    platFormCfg.serverDesc_CN020="S20-无敌舰队"
elseif G_curPlatName()=="9003001" or G_curPlatName()=="9003072" or G_curPlatName()=="9003073" or G_curPlatName()=="9003074" or G_curPlatName()=="9003075" or  G_curPlatName()=="9003076" or  G_curPlatName()=="9003077" or  G_curPlatName()=="9003079" or  G_curPlatName()=="9003082" or  G_curPlatName()=="9003083" or  G_curPlatName()=="9003084" or  G_curPlatName()=="9003096" or G_curPlatName()=="9001007" then
    platFormCfg.gameName="超级舰队"
    if G_curPlatName()=="9003077" then
        platFormCfg.contactUsInfo="客服QQ：3121006951\nQQ交流群：462296802"
    elseif G_curPlatName()=="9003071" then
        platFormCfg.contactUsInfo="qq客服：3121006951\n玩家交流群：462296802\n客服电话：4008220092转7"
    else
        platFormCfg.contactUsInfo="客服中心：gm.3k.com\n客服电话：020-8393 9553"
    end
    platFormCfg.serverDesc_CN001="S01-怒海争霸"
    platFormCfg.serverDesc_CN002="S02-扬帆起航"
    platFormCfg.serverDesc_CN003="S03-王牌战舰"
    platFormCfg.serverDesc_CN004="S04-海洋帝国"
    platFormCfg.serverDesc_CN005="S05-北洋舰队"
    platFormCfg.serverDesc_CN006="S06-全民皆兵"
    platFormCfg.serverDesc_CN007="S07-远洋追击"
    platFormCfg.serverDesc_CN008="S08-瞒天过海"
    platFormCfg.serverDesc_CN009="S09-兵临大洋"
    platFormCfg.serverDesc_CN010="S10-舰队争霸"
    platFormCfg.serverDesc_CN011="S11-怒海风云"
    platFormCfg.serverDesc_CN012="S12-苍龙咆哮"
    platFormCfg.serverDesc_CN013="S13-远渡重洋"
    platFormCfg.serverDesc_CN014="S14-舰队争锋"
    platFormCfg.serverDesc_CN015="S15-舰队风云"
    platFormCfg.serverDesc_CN016="S16-横扫大洋"
    platFormCfg.serverDesc_CN017="S17-诺曼登陆"
    platFormCfg.serverDesc_CN018="S18-海军上舰"
    platFormCfg.serverDesc_CN019="S19-蓝洋舰队"
    platFormCfg.serverDesc_CN020="S20-所向披靡"
    platFormCfg.serverDesc_CN021="S21-特拉法尔加"
    platFormCfg.serverDesc_CN022="S22-不沉的旗舰"
    platFormCfg.serverDesc_CN023="S23-苏门答腊岛"
    platFormCfg.serverDesc_CN024="S24-威克岛"
    platFormCfg.serverDesc_CN025="S25-关岛"
    platFormCfg.serverDesc_CN026="S26-好望角"
    platFormCfg.serverDesc_CN027="S27-火地岛"
    platFormCfg.serverDesc_CN028="S28-马里亚纳"
    platFormCfg.serverDesc_CN029="S29-北太平洋"
    platFormCfg.serverDesc_CN030="S30-南太平洋"
    platFormCfg.serverDesc_CN031="S31-北大西洋"
    platFormCfg.serverDesc_CN032="S32-斯卡帕湾"
    platFormCfg.serverDesc_CN033="S33-诺亚方舟"
    platFormCfg.serverDesc_CN034="S34-皇家方舟"
    platFormCfg.serverDesc_CN035="S35-铁底湾"
    platFormCfg.serverDesc_CN036="S36-珍珠港"
    platFormCfg.serverDesc_CN037="S37-中途岛"
    platFormCfg.serverDesc_CN038="S38-所罗门群岛"
    platFormCfg.serverDesc_CN039="S39-硫磺岛"
    platFormCfg.serverDesc_CN040="S40-马六甲"
    platFormCfg.serverDesc_CN041="S41-爪哇岛"
    platFormCfg.serverDesc_CN042="S42-加里曼丹岛"
    platFormCfg.serverDesc_CN043="S43-苏拉威西岛"
    platFormCfg.serverDesc_CN044="S44-南大西洋"
    platFormCfg.serverDesc_CN045="S45-白令海峡"
    platFormCfg.serverDesc_CN046="S46-鄂霍次克海"
    platFormCfg.serverDesc_CN047="S47-望加锡海峡"
    platFormCfg.serverDesc_CN048="S48-塔斯曼海"
    platFormCfg.serverDesc_CN049="S49-大堡礁"
    platFormCfg.serverDesc_CN050="S50-博斯普鲁斯"

elseif G_curPlatName()=="9004001" or G_curPlatName()=="9004002" or G_curPlatName()=="9004003" or G_curPlatName()=="9004004" or G_curPlatName()=="9004005" or G_curPlatName()=="9004006" or G_curPlatName()=="9004007" or G_curPlatName()=="9004008" or G_curPlatName()=="9004010" or G_curPlatName()=="9004011" or G_curPlatName()=="9004012" or G_curPlatName()=="9004013" or G_curPlatName()=="9004014" or G_curPlatName()=="9004015" or G_curPlatName()=="9004016" or G_curPlatName()=="9004017" or G_curPlatName()=="9004018" or G_curPlatName()=="9004019" or G_curPlatName()=="9004020" or G_curPlatName()=="9004021" or G_curPlatName()=="9004022" or G_curPlatName()=="9004023" or G_curPlatName()=="9004024" or G_curPlatName()=="9004025" or G_curPlatName()=="9004026" or G_curPlatName()=="9004027" or G_curPlatName()=="9004028" or G_curPlatName()=="9004029" or G_curPlatName()=="9004030" or G_curPlatName()=="9004031" or G_curPlatName()=="9004032" or G_curPlatName()=="9004035" or G_curPlatName()=="9004036" then
    platFormCfg.gameName="超級艦隊"
    platFormCfg.feedTitle="超級艦隊"
    platFormCfg.contactUsInfo=""
    platFormCfg.serverDesc_TW001="S01-無敵艦隊"
    platFormCfg.serverDesc_TW002="S02-海上堡壘"
    platFormCfg.serverDesc_TW003="S03-軍事要塞"
    platFormCfg.serverDesc_TW004="S04-海灣戰爭"
    platFormCfg.serverDesc_TW005="S05-北洋水師"
    platFormCfg.serverDesc_TW006="S06-黃海海戰"
    platFormCfg.serverDesc_TW007="S07-皇家海軍"
    platFormCfg.serverDesc_TW008="S08-大白艦隊"
    platFormCfg.serverDesc_TW009="S09-偷襲珍珠"
    platFormCfg.serverDesc_TW010="S10-公海艦隊"
    platFormCfg.serverDesc_TW011="S11-麗薩海戰"
    platFormCfg.serverDesc_TW012="S12-加勒比海"
    platFormCfg.serverDesc_TW013="S13-北方艦隊"
    platFormCfg.serverDesc_TW014="S14-聯合艦隊"
    platFormCfg.serverDesc_TW015="S15-白令海峽"
    platFormCfg.serverDesc_TW016="S16-對馬海戰"
    platFormCfg.serverDesc_TW017="S17-黑海艦隊"
    platFormCfg.serverDesc_TW018="S18-聖地亞哥"
    platFormCfg.serverDesc_TW019="S19-鄭和艦隊"
    platFormCfg.serverDesc_TW020="S20-七下西洋"
elseif G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
    platFormCfg.gameName={["de"]="Flotten Kommando",["en"]="Fleet Command",["nl"]="Super Vloot",["fr"]="Flotte Commandant",["es"]="Flota Comando"}
platFormCfg.contactUsInfo={["de"]="E-Mail(Deutsch):ff@movga.com",["en"]="E-Mail(English):fc@movga.com",["nl"]="E-Mail（Nederlands）：vc@movga.com",["fr"]="E-Mail（Français）:fr@movga.com",["es"]="E-Mail（español）：es@movga.com"}
    platFormCfg.feedTitle={["de"]="Flotten Kommando",["en"]="Fleet Command",["nl"]="Super Vloot",["fr"]="Flotte Commandant",["es"]="Flota Comando"}
elseif G_curPlatName()=="9006001" or G_curPlatName()=="9006002" then
    platFormCfg.gameName="Battleship Commander"
    platFormCfg.contactUsInfo="contact@onlygames.me"
    platFormCfg.feedTitle="Battleship Commander"
elseif G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007012" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010"  or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023" then
    if G_curPlatName()=="9007006" then
       platFormCfg.gameName="バトルシップオンライン"
    elseif G_curPlatName()=="9007013" then
        platFormCfg.gameName="オーシャンラストストーリー"
    elseif G_curPlatName()=="9007015" then
        platFormCfg.gameName="集え！40代のおっちゃん達"
    elseif G_curPlatName()=="9007017" then
        platFormCfg.gameName="バトルサマーウォーズ"
    elseif G_curPlatName()=="9007019" then
        platFormCfg.gameName="Warships"
    elseif G_curPlatName()=="9007021" then
        platFormCfg.gameName="艦隊ロワイヤル"
    elseif G_curPlatName()=="9007023" then
        platFormCfg.gameName="オーシャン"
    else
        platFormCfg.gameName="艦隊帝国"
    end
    platFormCfg.contactUsInfo="oceanlaststory@gmail.com"
elseif G_curPlatName()=="9008001" or G_curPlatName()=="9008002" then
    platFormCfg.gameName="Warship Commander"
    platFormCfg.contactUsInfo=""
    platFormCfg.feedTitle="Warship Commander"
elseif G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
    platFormCfg.gameName="Ocean Blitz"
    platFormCfg.contactUsInfo="Почта: oceanblitz2015@gmail.com\nВКонтакте: https://vk.com/oceanblitz2016"
    platFormCfg.feedTitle="Ocean Blitz"
elseif G_curPlatName()=="9010001" then
    platFormCfg.gameName="超级舰队"
    platFormCfg.contactUsInfo="客服QQ：3121006951\nQQ交流群：462296802"
elseif G_curPlatName()=="9011001" or G_curPlatName()=="9011002" or G_curPlatName()=="9011003" or G_curPlatName()=="9011004" or G_curPlatName()=="9011005" or G_curPlatName()=="9011006" then
    platFormCfg.gameName="슈퍼함대"
    platFormCfg.contactUsInfo="battleship@happyuniverse.com"
    platFormCfg.feedTitle="슈퍼함대"
elseif G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" then
    platFormCfg.gameName="Super Fleets"
    platFormCfg.contactUsInfo="sf@rjoy.com"
    platFormCfg.feedTitle="Super Fleets"
    
elseif G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
    platFormCfg.gameName="الأدميرال"
    platFormCfg.contactUsInfo="admiral@babilgames.com"
    platFormCfg.feedTitle="الأدميرال"

elseif G_curPlatName()=="9014001" or G_curPlatName()=="9014002" or G_curPlatName()=="9014005" then
    platFormCfg.gameName="Super Armada"
    platFormCfg.contactUsInfo="Email CS: efunsea@gmail.com\nFacebook: https://www.facebook.com/IDSuperArmada"
    platFormCfg.feedTitle="Super Armada"
elseif G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004"  then
    platFormCfg.gameName="Warship Commander"
    platFormCfg.contactUsInfo=""
    platFormCfg.feedTitle="Warship Commander"

end
function platFormCfg:changePlatCfg()
   if type(platFormCfg.gameName)==type(table) then
    wzCfg.youximingcheng=platFormCfg.gameName[G_getCurChoseLanguage()]
    else
        wzCfg.youximingcheng=platFormCfg.gameName
    end
end
