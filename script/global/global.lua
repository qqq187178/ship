--------以下是全局变量2
----以下代码上线需要检查----
G_Version=1   --前台C++代码程序版本,强制更新程序使用
G_ifDebug=deviceHelper:ifDebug()   --1:本地调试  0:正式地址
G_loginType=1 --1:第三方平台方式 2:绑定邮箱方式 3:rgame最新登录接口（无界面）
G_country="cn" --国服
G_language="" --简体中文
--获取币种的方法
G_loginAccountType=2 --登录账号方式  1:绑定的账号方式 2:游客方式
--G_luaVersion=1
G_isShowTip=false
G_blackListNum=100 --通讯录人数上限
G_mailListNum=30 --通讯录人数上限
G_encryptionTb={} --加密之后配置的表
--法语 与 英语 的LV 区分
G_ELV=" LV."
G_FLV=" Lv."
G_LV=nil--根据语言判断 使用哪种LV
G_isStoryAutoHero=false --关卡是否自动选取英雄
G_isAtkAutoHero=false --大地图是否自动选取英雄
G_isBuildingAnim=false -- 建筑是否动画中
G_SkinVersion=1

G_lastClickAudioTime = 0 -- 最近一次点击音效播放时间
G_loadingIsShowing = false -- 是否已经显示loading界面
G_moneyName=""--币种
G_noteIsShow=false--公告自动弹板是否已经弹出
G_versionMigrateIsShow=false--版本更新弹板是否已经弹出
G_playerEnergyMax=30
G_mainBaseShowLED=nil

G_transIndex=1 --异步翻译回调使用

G_isLoginGoole="-1" --专门为阿拉伯谷歌登陆用
G_isNeedLoginGooleF5=nil --需要刷新

G_isMustHttps=nil

G_newAllianceUI=1 -- 新版军团界面

-------------------------------------------------
--标题
G_mainTitleSize=30+2 --1
G_mainTitleColor=ccc3(211,211,211)
--子标题
G_subTitleSize=22+2 --4
G_subTitleColor=ccc3(101,227,254)
--标签页
G_tabTitleSize=26+2 --2/3
G_tabTitleColorSelected=ccc3(183,247,255)
G_tabTitleColorUnselected=ccc3(112,148,163)
--子标签页
G_subTabTitleSize=22+2 --2/3
G_subTabTitleColorSelected=ccc3(183,247,255)
G_subTabTitleColorUnselected=ccc3(112,148,163)
G_subTabTitleColorSelected1=ccc3(255,255,255)
--一般文字描述
G_textSize=20+2 --5
G_textColor=ccc3(255,255,255)--ccc3(205,253,255)--ccc3(140,221,255)
G_textSize2=18+2+2 --6
G_textColor2=ccc3(211,211,211)
--按钮
G_littleBtnSize=20+2 --7
G_littleBtnColor=ccc3(205,253,255)
G_midBtnSize=24+2 --8
G_midBtnColor=ccc3(205,253,255)
G_bigBtnSize=26+2 --9
G_bigBtnColor=ccc3(255,255,255)
G_orangeBtnSize=24+2 --10
G_orangeBtnColor=ccc3(254,246,206)
--文字颜色
G_attributeColor=ccc3(255,255,255) --11
G_notOwnedColor=ccc3(249,78,65) --12
G_ownedColor=ccc3(75,226,125) --13
G_timeColor=ccc3(255,255,255) --14
G_weakWarningColor=ccc3(227,139,105) --15
G_strongWarningColor=ccc3(249,78,65) --16
G_specialColor=ccc3(77,192,255) --17

G_PropertyColor18=ccc3(103,237,113) --18
G_PropertyColor19=ccc3(77,192,255) --19
G_PropertyColor20=ccc3(177,105,243) --20
G_PropertyColor21=ccc3(244,135,57) --21
G_PropertyColor22=ccc3(226,57,57) --22
G_PropertyColor23=ccc3(243,209,92) --23
G_PropertyColor24=ccc3(252,102,194) --24
G_PropertyColor25=ccc3(25,255,214) --25

G_PropertyColor26=ccc3(243,209,92) --26
G_PropertyColor27=ccc3(163,95,15) --27
G_PropertyColor28=ccc3(53,81,103) --28
G_PropertyColor29=ccc3(112,55,55) --29
-------------------------------------------------
G_t1=101
G_t2=102
G_t3=103
G_t4=104
G_t5=105
G_t6=106
G_t7=107
G_t8=108
G_t9=109
G_t10=110
G_t11=111
G_t12=112
G_t13=113
G_t14=114
G_t15=115
G_t16=116
G_t17=117

G_t18=118
G_t19=119
G_t20=120
G_t21=121
G_t22=122
G_t23=123
G_t24=124
G_t25=125
G_t26=126
G_t27=127
G_t28=128
G_t29=129
-------------------------------------------------
function getTTFLabelInfoByType(type,str)
    local size,color
    local isBold=false
    if(type<=100)then
        if(str and G_isIncludeChineseCharacter(str))then
            return type,G_textColor,isBold
        else
            return type,G_attributeColor,isBold
        end
        
    end
    if(type==101)then
        size=G_mainTitleSize
        color=G_mainTitleColor
    end
    if(type==102)then
        size=G_tabTitleSize
        color=G_tabTitleColorSelected
    end
    if(type==103)then
        size=G_subTabTitleSize
        color=G_subTabTitleColorSelected
    end
    if(type==104)then
        size=G_subTitleSize
        color=G_subTitleColor
        isBold=true
    end
    if(type==105)then
        size=G_textSize
        color=G_textColor
    end
    if(type==106)then
        size=G_textSize2
        color=G_textColor2
    end
    if(type==107)then
        size=G_littleBtnSize
        color=G_littleBtnColor
    end
    if(type==108)then
        size=G_midBtnSize
        color=G_midBtnColor
    end
    if(type==109)then
        size=G_bigBtnSize
        color=G_bigBtnColor
    end
    if(type==110)then
        size=G_orangeBtnSize
        color=G_orangeBtnColor
    end

    if(type>=111 and type<=117)then
        size=G_textSize
    end

    if(type==111)then
        color=G_attributeColor
    end
    if(type==112)then
        color=G_notOwnedColor
    end
    if(type==113)then
        color=G_ownedColor
    end
    if(type==114)then
        color=G_timeColor
    end
    if(type==115)then
        color=G_weakWarningColor
    end
    if(type==116)then
        color=G_strongWarningColor
    end
    if(type==117)then
        color=G_specialColor
    end
    local colors={
                    G_PropertyColor18,
                    G_PropertyColor19,
                    G_PropertyColor20,
                    G_PropertyColor21,
                    G_PropertyColor22,
                    G_PropertyColor23,
                    G_PropertyColor24,
                    G_PropertyColor25,
                    G_PropertyColor26,
                    G_PropertyColor27,
                    G_PropertyColor28,
                    G_PropertyColor29,
              }
    if(type>117 and type<=129)then
        color=colors[type-117]
        size=G_textSize
    end
    if G_isLongLanguage()==true then
        isBold=false
        size=size-2
        if type==106 then
            size=size-2+2
        elseif type==104 then
            size=size-4+4
        end
    end
    return size,color,isBold
end

function G_isIncludeChineseCharacter(str)
    if(str==nil)then
        return false
    end
    local lenInByte = #tostring(str)
    local isInclude = false
    for i=1,lenInByte do
        local curByte = string.byte(str, i)
        if curByte>0 and curByte<=127 then
        else
            isInclude = true
            break
        end
    end
    return isInclude
end

-- 树状结构输出table
function print_r(root,str)
    if(USE_PRINT_R and USE_PRINT_R==1)then
    else
        return
    end
    if(str)then
        print("----------")
        print(str)
    end
    if(type(root)=="table")then
        print("----------")
        local cache = {  [root] = "." }
        local function _dump(t,space,name)
            local temp = {}
            for k,v in pairs(t) do
                local key = tostring(k)
                if cache[v] then
                    table.insert(temp,"+" .. key .. " {" .. cache[v].."}")
                elseif type(v) == "table" then
                    local new_key = name .. "." .. key
                    cache[v] = new_key
                    table.insert(temp,"+" .. key .. _dump(v,space .. (next(t,k) and "|" or " " ).. string.rep(" ",#key),new_key))
                else
                    table.insert(temp,"+" .. key .. " [" .. tostring(v).."]")
                end
            end
            return table.concat(temp,"\n"..space)
        end
        print(_dump(root, "",""))
        print("----------")
    else
        print("type error:",root)
    end
end
-------------------------------------------------

function G_getBHVersion() --是否为国内版号版本

     if base.banhao == 0 then
        return 1
    end
    -- if G_getCurChoseLanguage()=="cn" and G_curPlatName()~="4" and G_curPlatName()~="efunandroiddny" then
    -- if (G_isIOS()==false  and playerVoApi:getPlayerLevel() < 6 and playerVoApi:getOlt() < 1800 ) or  base.isCheckVersion == 1 then--if( (安卓&&（等级<6&&在线时长<1800）) || 白名单人员 ) 
    if ((G_curPlatName()=="9010001") and (playerVoApi~=nil and playerVoApi:getPlayerLevel() <= 15)) or  base.isCheckVersion == 1 then
        return 2
    else
        return 1
    end
end

function G_luaVersion() --前台lua脚本版本,通知玩家及时更新程序时使用
    local luav="1"
    if platCfg.platCfgLuaVersion[G_curPlatName()]~=nil then
        luav=platCfg.platCfgLuaVersion[G_curPlatName()]
    end
    return tonumber(luav)
end

function G_curPlatName() --"0":appstore  "1":快用  "2":yeahmobi "3":efunIOS "googleplay":google  "qihoo":360 "memoriki":memoriki
    if PlatformManage~=nil then  
         return PlatformManage:shared():getPlatformType()
    end
    return "0"
end

-- 皮肤版本号 0 是旧版  1 是新版
function G_getSkinVersion()
    return G_SkinVersion
   --[[ if G_SkinVersion==nil then
        local skinVersion = 1
        local newSkinPlat = platCfg.platNewSkinVersion[G_curPlatName()]
        if newSkinPlat ~= nil then
            if type(newSkinPlat)=="table" then
                local thetmpTb={}
                thetmpTb["action"]="getChannel"
                local thecjson=G_Json.encode(thetmpTb)
                local thechannelid = G_accessCPlusFunction(thecjson)
                local mainChannelID=Split(thechannelid,"_")[1]

                local newskinChannelID = newSkinPlat[mainChannelID]
                if newskinChannelID == nil then
                    newskinChannelID = newSkinPlat["shipNoChannelId"]
                end
                if newskinChannelID ~= nil and type(newskinChannelID)=="table" then
                    for k,v in pairs(newskinChannelID) do
                        if tostring(v) == tostring(G_Version) then
                          skinVersion = 0
                        end
                    end
                end
            else
                  skinVersion = tonumber(newSkinPlat)
            end
        end
        G_SkinVersion=skinVersion
        return G_SkinVersion
    else
        return G_SkinVersion
    end--]]
end

--分阶段引导的开关
function G_phasedGuideOnOff()
    if platCfg.platCfgPhasedGuide[G_curPlatName()] and playerVoApi and playerVoApi:getRegdate()>1426840430 then
          require "luascript/script/game/newguid/phasedGuideMgr"
          require "luascript/script/config/gameconfig/phasedGuideCfg"
          require "luascript/script/game/scene/scene/touchScene"
        

        return true
    else
        return false
    end
end

--vip队列提示的开关
function G_vipQueueOpen()
    --if platCfg.platVIPQueue[G_curPlatName()] and playerVoApi and playerVoApi:getRegdate()>1427695179 then
    if playerVoApi and playerVoApi:getRegdate()>1427695179 then
        return true
    else
        return false
    end
end

---以下--根据平台变换参数----
if platCfg.platCfgDefaultLocal[G_curPlatName()]~=nil then
    G_country=platCfg.platCfgDefaultLocal[G_curPlatName()]
end
if deviceHelper~=nil and deviceHelper.getCVersion~=nil then
    G_Version=deviceHelper:getCVersion()
else
    G_Version=1
end
if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 or platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then
    G_loginType=2
end
---以下--根据平台变换参数----
function G_isIOS()
    if deviceHelper:getDeviceSystemName()=="iPhone OS" or deviceHelper:getDeviceSystemName()=="iOS" or deviceHelper:getDeviceSystemName()=="iPadOS" then
        return true
    else
        return false
    end
end

function G_isShowShareBtn()
    if G_loginType==1 and platCfg.platCfgShowShareBtn[G_curPlatName()]~=nil and (G_curPlatName()=="9009001" or (G_curPlatName()=="9009002" and G_Version>=8) or G_curPlatName()=="9009005") then
        return true
    end
    if base.ifFriendOpen==1 then
        local curPlatform =G_curPlatName()
        if G_loginType==1 and platCfg.platCfgShowShareBtn[curPlatform]~=nil then --facebook显示分享
            if (G_curPlatName()=="9006001" or G_curPlatName()=="9006002") and G_loginAccountType==2 then
                return false
            elseif G_curPlatName()=="9005002" and G_Version==26 then
                return false
            end
            return true
        elseif G_loginType==2 and platCfg.platCfgShowShareBtn[curPlatform]~=nil then --facebook显示分享
            return true
        end
    end
    return false
end

function G_getCountry()
    local gcountry=""
    
    if G_isIOS() then
        if G_curPlatName()=="0" or G_curPlatName()=="2" then
            if G_getCurAppstoreLocal()~="" then
                local appLocal = G_getCurAppstoreLocal();
                gcountry= Split(Split(appLocal,"=")[1],"@")[1]
            end
        elseif platCfg.platCfgCountry[G_curPlatName()]~=nil  then
            gcountry=platCfg.platCfgCountry[G_curPlatName()]
        end
    else
            gcountry=G_getCurAppstoreLocal()
    end

    return gcountry
end

function G_judgeEncryption(type,fee)
    if #G_encryptionTb==0 then
        local tmpStoreCfg={}
        if platCfg.platCfgStoreCfg[G_curPlatName()]~=nil then
            tmpStoreCfg=platCfg.platCfgStoreCfg[G_curPlatName()]
        else
            tmpStoreCfg=localCfg
        end
        for k,v in pairs(tmpStoreCfg["money"][GetMoneyName()]) do
            local num=tonumber(v)*5
            G_encryptionTb[k]=num.."rayjoy"
        end
    end
    local isCheating=false
    if type~=nil and fee~=nil then
        local num=tonumber(fee)*5
        if num.."rayjoy"~=G_encryptionTb[type] then
            isCheating=true
  
        end
    end
    return isCheating
end

function G_getCurAppstoreLocal()
    local curLocal="zh_TW@currency=TWD";
    if AppStorePayment:shared().getCurAppstoreLocal~=nil then
        curLocal=AppStorePayment:shared():getCurAppstoreLocal()
    end
    if G_curPlatName()=="1" or G_curPlatName()=="42" then --快用平台
        curLocal="zh_CN@currency=CNY"
    end
    return curLocal
end

function GetMoneyName()
  local moneyName="TWD"
  if G_curPlatName()=="0" or G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
      if G_moneyName=="" then
        if playerVoApi and playerVoApi:getUid() then
            local tmpTb={}
            tmpTb["action"]="customAction"
            tmpTb["parms"]={}
            tmpTb["parms"]["type"]="1"
            tmpTb["parms"]["value"]="getCurrency"
            local cjson=G_Json.encode(tmpTb)
            local currencyName = G_accessCPlusFunction(cjson)
            if currencyName and currencyName~="" and currencyName~="_" then
                local  tmpStoreCfg=platCfg.platCfgStoreCfg[G_curPlatName()]
                if tmpStoreCfg==nil then
                    tmpStoreCfg=localCfg
                end
                if tmpStoreCfg["moneyType"][currencyName]==nil then
                    if platCfg.platCfgMoneyName[G_curPlatName()]~=nil then
                        currencyName=platCfg.platCfgMoneyName[G_curPlatName()]
                    end
                end
                G_moneyName=currencyName
                do return G_moneyName end
            end
        end
      else
        do return G_moneyName end
      end
  end


  if G_isIOS() then

        if platCfg.platCfgMoneyName[G_curPlatName()]~=nil then
            moneyName=platCfg.platCfgMoneyName[G_curPlatName()]
        else
            if G_getCurAppstoreLocal()~="" then
                local appLocal = G_getCurAppstoreLocal();
                moneyName=Split(appLocal,"=")[2]
            end
            local  tmpStoreCfg=platCfg.platCfgStoreCfg[G_curPlatName()]
            if tmpStoreCfg==nil then
                tmpStoreCfg=localCfg
            end
            if tmpStoreCfg["moneyType"][moneyName]==nil then
                moneyName="TWD"
            end
        end
  else
     --安卓
    if PlatformManage~=nil then --判断是否存在PlatformManage类
        if platCfg.platCfgMoneyName[G_curPlatName()]~=nil then
            moneyName=platCfg.platCfgMoneyName[G_curPlatName()]
        else --特殊的平台写在这里

        end
    end
  
  end

    return moneyName
end

--获取当前设备的毫秒时间戳
function G_getCurDeviceMillTime()
    if SocketHandler.getMillSecondTime~=nil then
        return SocketHandler:getCurSecondTime()*1000+SocketHandler:getMillSecondTime()
    else
        return SocketHandler:getCurTime()
    end
end


----以上代码上线需要检查----



G_VisibleSize =CCDirector:sharedDirector():getVisibleSize()
G_VisibleSizeWidth = G_VisibleSize.width
G_VisibleSizeHeight = G_VisibleSize.height
G_SW = G_VisibleSize.width
G_SH = G_VisibleSize.height

G_MainUIImage="scene/mainUIImage.plist"
G_HomeBuildingImage="homeBuilding/home_building.plist"
G_BoardUIImage="scene/boardUI.plist"
G_VSAnimation="WarImage/VSAnimation.plist"
G_BoomEffect="WarImage/boomEffect.plist"
G_AllIcon="public/allIcon.plist"
G_AllIcon2="public/AllIcon2.plist"
G_BoardExpendUI="scene/boardExpendUI.plist"
G_LogoImage="scene/logoImage.plist"
G_BuildingAnimSrc="homeBuilding/buildingAnim.plist"
G_TankDieAni="WarImage/tankDieAni.plist"

G_Tank1EffectSrc="ship/effect_1.plist"
G_TankBulletSrc="ship/tankbullet.plist"
G_Zawu="WarImage/zawu.plist"
G_StoryImage="story/storyImage.plist"
G_ImageSetting="public/imageSetting.plist"
G_NewHitAni="WarImage/newHitAni.plist"
G_BirdAndWaterImage="scene/birdAndWaterImage.plist"
G_Tank1="ship/tank1.plist"
G_Tank2="ship/tank2.plist"
G_ChatImage="public/chatImage.plist"
G_AccessoryCommonImage="public/accessoryCommonImage.plist"
G_NewCommonImage="public/newCommonImage.plist"
G_StoryCheckPointBg="boatImage/story/CheckpointBg.jpg"

G_ZD1Src="ship/zd.png"
G_FontSrc="WarImage/number_attack_new.fnt"
G_FontSrcDouble="WarImage/number_attack_double.fnt"
G_FontAlliance="public/allianceWar2/allianceWar2_number.fnt"
--G_MissSrc="WarImage/miss.fnt"
G_GoldFontSrc="public/number_Gold.fnt"
G_GoldFontSrc2="public/number_Gold2.fnt"
G_EmojiFontSrc="fonts/android_emoji.ttf"
G_SocketConnect=true
G_ColorWhite=ccc3(255, 255, 255)
G_ColorBlack=ccc3(50, 50, 50)
G_ColorRed=G_notOwnedColor--ccc3(255, 50, 50)
G_ColorRed2=ccc3(108, 29, 33)
G_ColorYellow=ccc3(255, 235, 164)
G_ColorYellowPro=ccc3(140,221,255)--ccc3(240, 194, 33)
G_ColorYellowPro2=ccc3(240, 194, 33)
G_ColorYellow2=ccc3(255, 204, 0)--非常醒目的亮色的橙黄色
--G_ColorGreen=ccc3(70, 181, 125)
G_Color_Build_Name=ccc3(239,231,13)
G_ColorBlue=ccc3(140,221,255)--ccc3(0, 255, 255)
G_ColorBlue2=ccc3(16, 63, 251)
G_ColorPurple=ccc3(218, 112, 214)
G_ColorOrange=ccc3(255, 97, 0)
--G_ColorGreen2=ccc3(14, 182, 97)
G_ColorGreen2=G_ColorBlue
--G_ColorGreen1=ccc3(56,246,154)
G_ColorGreen1=G_ColorBlue2
G_ColorGreen=ccc3(140,221,255)--G_ColorBlue
G_ColorGray=ccc3(96,96,96)
G_ColorOrange=ccc3(255,96,0)
G_ColorOrange2=ccc3(255, 145, 0)
--G_ColorGray=ccc3(144,144,144)
--G_TabLBColorGreen=ccc3(44,143,104)
G_TabLBColorGreen=ccc3(0,169,189)--亮青色 --ccc3(1,140,157)--暗青色 --ccc3(50,110,178)--蓝色
G_ColorAllianceYellow=ccc3(202,137,35)
G_ColorGreenNew=ccc3(56,246,154)
G_ColorAccessoryIndex=ccc3(0,110,204) -- 配件序列号的浅蓝色
G_ColorAutoUpgradeTime=ccc3(4,212,4)

G_ColorGreenLine=G_ownedColor--ccc3(0,255,0) -- 行军路线的纯绿色

G_ColorYellowTask=ccc3(238,222,132)
G_ColorGreenTask=ccc3(41,208,49)
G_ColorPowerLabel=ccc3(255,247,211)

G_ColorBuildTitle=ccc3(94,219,255)

if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
    G_ColorGreen=ccc3(0, 255, 255)
    G_ColorGreen2=ccc3(0, 255, 255)
    G_TabLBColorGreen=ccc3(0, 255, 255)
end

--聊天高级vip文字变颜色
G_ColorVipChat=ccc3(246,120,37)

-- 跨服战冠军走马灯文字颜色
G_ColorYellowDay=ccc3(255,216,0)
G_ColorYellowNight=ccc3(246,255,145)
-- 跨服战鲜花总数蓝色
G_ColorBlueFlower=ccc3(0,162,255)
-- 跨服战鲜花总数红色
G_ColorRedFlower=ccc3(255,29,29)
-- 超级装备：绿色
G_ColorEquipGreen=G_PropertyColor18 --ccc3(94,204,15)
-- 超级装备：蓝色
G_ColorEquipBlue=G_PropertyColor19 --ccc3(33,191,225)
-- 超级装备：紫色
G_ColorEquipPurple=G_PropertyColor20 --ccc3(175,92,255)
-- 超级装备：橙色
G_ColorEquipOrange=G_PropertyColor21 --ccc3(237,118,28)
-- 每日捷报 赞的颜色
G_ColorDailyNewsPraise=ccc3(79,113,170)

-- 富文本文字可选颜色
G_RichColorTb={ write=G_attributeColor, red=G_ColorRedFlower, green=G_ColorEquipGreen, blue=G_ColorEquipBlue, purple=G_ColorEquipPurple, orange=G_ColorEquipOrange, yellow=G_ColorYellow, g4=ccc3(101,227,254), gold=G_ColorYellow2, pink=G_PropertyColor24}

-- 群雄争霸 好看的浅蓝色
G_ColorServerLocalBlue=ccc3(71,207,251)



G_ColorKillRaceVictory = ccc3(255,251,140)
G_ColorKillRaceLose = ccc3(166,166,166)

G_iconBgTb={"greenBg.png", "blueBg.png", "purpleBg.png", "orangeBg.png", "redBg.png"}
G_ColorAiTb={G_ColorEquipGreen, G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange, G_PropertyColor22, G_PropertyColor23, G_PropertyColor24, G_PropertyColor25}
G_ColorAirShipTb={G_attributeColor,G_ColorEquipGreen, G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange, G_PropertyColor22, G_PropertyColor23, G_PropertyColor24, G_PropertyColor25}
G_ColorAiTb2={G_ColorWhite, G_ColorEquipGreen, G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange, G_PropertyColor22, G_PropertyColor23, G_PropertyColor24, G_PropertyColor25}

G_Json=require "cjson"

function G_Json_decode( str )
    local function _json_decode(str)
        return G_Json.decode(str)
    end
    local ok, t = pcall(_json_decode, str)
    if not ok then
        return nil
    end
    return t
end

-----------------推送消息tag类型---------------------
G_BuildUpgradeTag=1
G_TechUpgradeTag=2
G_TankProduceTag=3
G_TankUpgradeTag=4
G_ItemProduceTag=5
G_EnergyFullTag=6
G_timeTag=7
G_timeTag2=8
G_protectTag=9--玩家保护时间到的信息推送
G_boatRaceStartTag1=10 -- 大洋牛仔比赛开始推送(上午)
G_boatRaceStartTag2=11 -- 大洋牛仔比赛开始推送(下午)
---------------------------------------------------


-----------------本地缓存的用户信息key----------------
G_local_username="tank_username" --有效的用户名
G_local_userpassword="tank_userpassword"  --有效的用户密码

G_local_isguest="tank_isguest" --是否是游客登陆
G_local_payment="appstorePayment" --支付串
G_local_paymentUid="appstorePaymentUID" --支付串Uid
G_local_autoDefence="gameSettings_autoDefence"
G_local_showBaseSkin="gameSettings_showBaseSkin" -- 是否显示基地皮肤
G_local_showSelfVip="gameSettings_showSelfVip" --是否显示自己vip标识
G_local_showVipForEmail="gameSettings_showVipForEmail" --战报和邮件中是否显示自己vip标识
G_GameSettings={"gameSettings_fleetArrive","gameSettings_musicSetting","gameSettings_effectSetting","gameSettings_mainTaskGuide","gameSettings_showQuickTech","gameSettings_showQuickBuild","gameSettings_showNightScene","gameSettings_hideBuildNameWhenMove","gameSettings_showBaseSkin","gameSettings_showSelfVip","gameSettings_showVipForEmail","gameSettings_showWorldCup","gameSettings_playYearNewMusic","gameSettings_cleanTroops"}  --设置面板对应的选项
  --设置面板对应的选项
G_local_lastLoginSvr="lastLogin_svr_"  --最后登录的服务器
G_local_curLanguage="languageChoose" --当前选择的语言
G_local_rectLoginSvr="recent_svr_" --最近登陆过的服务器

G_local_showNoticeTime="showNoticeTime" --用户点击显示公告的时间
G_local_svrcfg="tank_serverCfg" --缓存服务器返回的配置
G_local_svrcfgMix="tank_serverCfg_mix" --缓存服务器返回的配置
G_local_svrCfgVersion="tank_serverCfgVersion" --服务器配置的版本信息
G_local_onlinePackage="onlinePackage_onlineTime" --服务器配置的版本信息
G_local_acOnlineReward="onlinePackage_acOnlineTime" --在线送好礼活动 在线时间

G_local_BossAttackSelf="boss_attackSelf" --世界boss 自动攻击

G_local_rayAccount="tank_rayaccount" --rayjoy自己的账号
G_local_guestAccount="tank_guestaccount" --游客账号
G_local_privateChat="chat_privateChat"--私聊
G_local_teamChat="chat_teamChat"--军团聊天
G_local_pushUserID="Push_Userid"--私聊


G_local_Google_login="goole_login"

G_local_login_laststime="local_login_laststime"  --上一次登录时间
G_local_update_lastetime="local_update_lastetime" -- 最后一次刷新时间（客户端2分钟更新一次）

-- 物品数量存储在本地的索引，tab子页签1与2调换位置，所以这里的索引也需要调换位置
G_local_propt_num_tb={"local_prop_num_2","local_prop_num_1","local_prop_num_3","local_prop_num_4"}


----------------------------------------------------
--聊天高级vip文字变颜色起始和截止时间 
G_chatVipColorStartTime=1424188800  --2015年2月18日00:00
G_chatVipColorEndTime=1425571140    --2015年3月5日23:59

G_noticeStartTime=1390878000     --显示公告的起始时间 2014年1月28日11:00
--G_noticeStartTime=0     --显示公告的起始时间 2014年1月28日11:00
G_noticeEndTime=1392429600       --不显示公告的时间 2014年2月15日10:00

G_lastPushMsgFromServerTime=G_getCurDeviceMillTime()
G_CheckMem={}
setmetatable(G_CheckMem,{__mode="kv"})
--弱表
G_WeakTb={}
setmetatable(G_WeakTb,{__mode="kv"})

--存公会板子的表，每次有板子弹出的时候加入表中，关闭的时候清空，用来被踢出的时候关闭公会板子
G_AllianceDialogTb={}
setmetatable(G_AllianceDialogTb,{__mode="kv"})
G_isRefreshAllianceMemberTb=false
G_isRefreshAllianceApplicantTb=false
G_isRefreshAllianceWar=false
G_isRefreshGetpoint=true

--存军团战板子的表，用来判断是否弹出战斗结束结算面板
G_AllianceWarDialogTb={}
--当前的语言名字，也是加载的语言文件的文件名
G_CurLanguageName=""
setmetatable(G_AllianceWarDialogTb,{__mode="kv"})

--存smallDialog板子
G_SmallDialogDialogTb={}
setmetatable(G_SmallDialogDialogTb,{__mode="kv"})

G_heroImage={}
--存放英雄头像和技能图片名字的Tb

G_lastChatInfo="" --最近一次输入的聊天信息

--存储聊天表情页签idx
G_lastChatLookTabIdx = 0

-- 拖动阵型的对象存储起来，防止多对象调用
G_editLayer = {}

--------以上是全局变量


--------以下是全局方法
--获取强制更新包地址的方法
function G_getFLUpdateUrl()
    local strUrl=""

    if platCfg["platCfgUpdateUrl"][G_curPlatName()]~=nil then
        strUrl=platCfg["platCfgUpdateUrl"][G_curPlatName()]
        if G_curPlatName()=="9" then
            local tmpTb={}
            tmpTb["action"]="getFlCoopId"
            local cjson=G_Json.encode(tmpTb)
            local flCoopIdStr=G_accessCPlusFunction(cjson)
            strUrl=strUrl..flCoopIdStr
        end
    end
    
    return strUrl
end

function G_dayin(tmpTb)
    print("打印的TB",G_Json.encode(tmpTb))
end

--释放英雄图片内存的方法
function G_releaseHeroImage()
    for k,v in pairs(G_heroImage) do
        CCTextureCache:sharedTextureCache():removeTextureForKey(v)
    end


end

--根据服务器ID获取服务器名称
function GetServerNameByID(id)
    local oldZoneName,zoneName
    -- ios能看见3k混服之前的210个服
    if (G_curPlatName()=="9002002") and tonumber(base.curZoneID) >= 211 and serverCfg.mixAllServer and tonumber(id) < 211 then
        for kk,vv in pairs(serverCfg.mixAllServer) do
            for k,v in pairs(vv) do
                if v.oldzoneid and tonumber(id) == tonumber(v.oldzoneid) then
                    oldZoneName = v.name
                    break
                elseif tonumber(id) == tonumber(v.zoneid) and (tonumber(v.oldzoneid) == nil or tonumber(v.oldzoneid) == 0) then
                    zoneName = v.name
                    break
                end
            end
        end

        if oldZoneName then
            return GetServerName(oldZoneName,"3k_")
        end

        if zoneName then
            return GetServerName(zoneName,"3k_")
        end
    -- 3k能看见ios迁移的601~727服
    elseif (G_curPlatName()=="9001001" or G_curPlatName()=="9001007") and serverCfg.mixAllServer and (tonumber(id) >= 601 and tonumber(id) <= 727) then
        for kk,vv in pairs(serverCfg.mixAllServer) do
            for k,v in pairs(vv) do
                if v.oldzoneid and tonumber(id) == tonumber(v.oldzoneid) then
                    oldZoneName = v.name
                    break
                elseif tonumber(id) == tonumber(v.zoneid) and (tonumber(v.oldzoneid) == nil or tonumber(v.oldzoneid) == 0) then
                    zoneName = v.name
                    break
                end
            end
        end

        if oldZoneName then
            return GetServerName(oldZoneName,"iOS_")
        end

        if zoneName then
            return GetServerName(zoneName,"iOS_")
        end
    else
        if serverCfg.allserver then
            for kk,vv in pairs(serverCfg.allserver) do
                for k,v in pairs(vv) do
                    if v.oldzoneid and tonumber(id) == tonumber(v.oldzoneid) then
                        oldZoneName = v.name
                        break
                    elseif tonumber(id)==tonumber(v.zoneid) and (tonumber(v.oldzoneid) == nil or tonumber(v.oldzoneid) == 0) then
                        zoneName = v.name
                        break
                    end
                end
            end
        end
    end

    if oldZoneName then
        return GetServerName(oldZoneName)
    end

    if zoneName then
        return GetServerName(zoneName)
    end

    return "Mysterious Server"
end

--获取服务器名称，分平台显示
function GetServerName(serverName,addMixName)
    local serverNameStr=serverName
    if serverNameStr and serverNameStr~="" then
        local serverNameArr=Split(serverNameStr,"-")
        if serverNameArr then
            if platFormCfg and platFormCfg["serverDesc_"..(serverNameArr[1] or "")..(serverNameArr[2] or "")] then
                serverNameStr=platFormCfg["serverDesc_"..(serverNameArr[1] or "")..(serverNameArr[2] or "")]
            end
        end
        local tmpServerNameStr=""
        if type(serverNameStr)~=type(table) then
            tmpServerNameStr= serverNameStr
        else
            tmpServerNameStr= serverNameStr[G_getCurChoseLanguage()]
        end
        
        if platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]~=nil then
              local tmpServerIndex=Split(tmpServerNameStr,"-")[1]
              for sidx=1,string.len(tmpServerIndex) do
                 local svrIndex=string.sub(tmpServerIndex,sidx)
                 if tonumber(svrIndex)~=nil then
                     do
                         return string.sub(tmpServerIndex,1,sidx-1)..(tonumber(svrIndex)-tonumber(platCfg.platCfgSetStartServerAsFirst[G_curPlatName()])+1).."-"..Split(tmpServerNameStr,"-")[2]
                     end
                 end
              end
        end
        if (G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047") and G_getCurChoseLanguage()~="fr" then
            if serverNameArr[1] and string.find(serverNameArr[1],"FR") then
                local name=serverNameArr[1]
                tmpServerNameStr="FR-0"..Split(name,"FR")[2]
            end
        end

        --混服服务器名字添加平台标识
        if addMixName then
            tmpServerNameStr = addMixName..tmpServerNameStr
        end

        do
            return tmpServerNameStr
        end
    end
    return ""
end

function GetBMLabel(key,src,size)
    
    local colorCC3=nil

    local colcfg=colorCfg[key]
    if colcfg~=nil then
        -- local colorArray=Split(colcfg,",")
        colorCC3=colcfg--ccc3(tonumber(colorArray[1]),tonumber(colorArray[2]),tonumber(colorArray[3]))
    end

    local bmLabel=CCLabelBMFont:create(key,src)
    --bmLabel:setScale(size/28)
    bmLabel:setAnchorPoint(CCPointMake(0.5,0.5))

    if colorCC3 then
        bmLabel:setColor(colorCC3)
    end
    return bmLabel
end
--key:显示文字 size:文字大小 ,dimensions:文字显示区域大小,hAlignment:左右中对其,vAlignment:上下对齐
function GetTTFLabelWrap(key,size,dimensions,hAlignment,vAlignment,fontType,removeRichTag)
    local size,color,isBold = size,G_textColor,false
    if(type(size)=="string")then
        local numStrs = Split(size,"_")
        size,color,isBold = getTTFLabelInfoByType(tonumber(numStrs[1]),key)
        size = tonumber(numStrs[2])
    else
        size,color,isBold = getTTFLabelInfoByType(size,key)
    end

    if key==nil then
        key=""
    end

    local keys = {}
    local tmpKey = ""
    local flag = false
    if string.find(key,"%(")~=nil and Split(key, "%)")[2]=="" then
        keys = Split(key, "%(")
        tmpKey = keys[1]
        flag = true
    elseif(string.find(key,"%*")~=nil) then
        keys = Split(key, "%*")
        tmpKey = keys[1]
        flag = true
    else
        tmpKey = key
    end

    local colorCC3=nil

    local colcfg=colorCfg[tmpKey]
    if colcfg~=nil then
        -- local colorArray=Split(colcfg,",")
        colorCC3=colcfg--ccc3(tonumber(colorArray[1]),tonumber(colorArray[2]),tonumber(colorArray[3]))
    end

    if G_isIOS() and G_curPlatName() == "11" and G_Version<10 then
        key=key.."\n"
    end
    if G_isIOS() and G_curPlatName() == "4" and G_Version==4 then
        key=key.."\n"
    end


    if G_getCurChoseLanguage()=="ar" and hAlignment~=kCCTextAlignmentCenter then
        hAlignment=kCCTextAlignmentRight
    end
    if removeRichTag==true then
        if string.find(key,"<raycolor>")~=nil then
            key=string.gsub(key,"<raycolor>","")
            -- 移除所有颜色字段
            for k,v in pairs(G_RichColorTb) do
                key=string.gsub(key,"<color"..k..">","")
            end
        end
    end
    local bmLabel
    if(isBold)then
        bmLabel=CCLabelTTF:create(key,(fontType==nil and "Helvetica-Bold" or fontType),size,dimensions,hAlignment,vAlignment)
    else
        bmLabel=CCLabelTTF:create(key,(fontType==nil and "Helvetica" or fontType),size,dimensions,hAlignment,vAlignment)
    end
    if G_isIOS() and G_curPlatName() == "11" and G_Version<10  then
        local szz=bmLabel:getContentSize()

        bmLabel:setContentSize(CCSizeMake(szz.width,szz.height+10));
    end
    if G_isIOS() and G_curPlatName() == "4" and G_Version==4 then
        local szz=bmLabel:getContentSize()
        bmLabel:setContentSize(CCSizeMake(szz.width,szz.height+10));
    end

    if colorCC3 then
        bmLabel:setColor(colorCC3)
    else
        bmLabel:setColor(color)
    end
    bmLabel:setAnchorPoint(CCPointMake(0.5,0.5))
    return bmLabel
end
 
-- 变颜色的label
function getRichLabel(key,size, dimension)
    if key==nil then
    key="nil"
    end

    -- dimensions lable的面积（宽和高）
    local params = {
    text = key,
    fontSize = size,
    dimensions = dimension,
    }
    require "luascript/script/componet/richLabel"
    local testLabel = richLabel:new()
    local label, pureStr = testLabel:init(params)

    return label, pureStr
end

function GetTTFLabel(key,size,boldFlag)
    local size,color,isBold = size,G_textColor,false
    if(type(size)=="string")then
        local numStrs = Split(size,"_")
        size,color,isBold = getTTFLabelInfoByType(tonumber(numStrs[1]),key)
        size = tonumber(numStrs[2])
    else
        size,color,isBold = getTTFLabelInfoByType(size,key)
    end
    --强制加粗
    if boldFlag == true then
        isBold = true
    end
     
    if key==nil then
        key="nil"
    end

    local keys = {}
    local tmpKey = ""
    local flag = false
    -- 条件:字符串中有"("且以")"结尾
    if string.find(key,"%(")~=nil and Split(key, "%)")[2]=="" then
        keys = Split(key, "%(")
        tmpKey = keys[1]
        flag = true
    elseif string.find(key,"%*")~=nil and G_isIncludeChineseCharacter(Split(key, "*")[2])==false then --字符串中有"*"且后半部分不包含汉字
        keys = Split(key, "%*")
        tmpKey = keys[1]
        flag = true
    else
        tmpKey = key
    end

    local colorCC3=nil

    local colcfg=colorCfg[tmpKey]
    if colcfg~=nil then
        -- local colorArray=Split(colcfg,",")
        colorCC3=colcfg--ccc3(tonumber(colorArray[1]),tonumber(colorArray[2]),tonumber(colorArray[3]))
    end

    local bmLabel
    if(isBold)then
        bmLabel=CCLabelTTF:create(key,"Helvetica-Bold",size)
    else
        bmLabel=CCLabelTTF:create(key,"Helvetica",size)
    end
    bmLabel:setAnchorPoint(CCPointMake(0.5,0.5))
    if colorCC3 then
        bmLabel:setColor(colorCC3)
    else
        bmLabel:setColor(color)
    end
    return bmLabel
end

function GetAllTTFLabel(key,size,anchorPoint,position,parent,zOrder,color,dimensions,hAlignment,vAlignment,fontType)
    if key==nil then
        key="nil"
    end

    local temLabel
    if dimensions then
        temLabel=GetTTFLabelWrap(key,size,dimensions,hAlignment,vAlignment,fontType)
    else
        temLabel=GetTTFLabel(key,size)
    end
    if color then
        temLabel:setColor(color)
    end
    if parent then
        if zOrder then
            parent:addChild(temLabel,zOrder)
        else
            parent:addChild(temLabel)
        end
    end
    if anchorPoint then
        temLabel:setAnchorPoint(anchorPoint)
    end
    if position then
        temLabel:setPosition(position)
    end
    return temLabel
end

function SizeOfTable(tb)
    local size=0
    if tb==nil or type(tb)~="table" then
        return size
    end
    for k,v in pairs(tb) do
        size=size+1
    end
    return size
end

function Split(szFullString, szSeparator)
    local nFindStartIndex = 1
    local nSplitIndex = 1
    local nSplitArray = {}
    if szFullString==nil or type(szFullString)~="string" then
        -- deviceHelper:luaPrint("Split String ERROR "..tostring(szFullString))
        return nSplitArray
    end
    while true do
       local nFindLastIndex = string.find(szFullString, szSeparator, nFindStartIndex)
       if not nFindLastIndex then
        nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, string.len(szFullString))
        break
       end
       nSplitArray[nSplitIndex] = string.sub(szFullString, nFindStartIndex, nFindLastIndex - 1)
       nFindStartIndex = nFindLastIndex + string.len(szSeparator)
       nSplitIndex = nSplitIndex + 1
    end
    return nSplitArray
end

--node:父容器 point:坐标 tagPro:proGress tag值  tagLabel: label tag值 labelText:显示的文字 spriteNameBg:背景图帧名 spriteNamePro:前景图帧名 tagBg:背景图tag zOrder:进度条的层级 newStyleSprite:进度条背景图只有一半，需要拼接
function AddProgramTimer(node,point,tagPro,tagLabel,labelText,spriteNameBg,spriteNamePro,tagBg,scaleX,scaleY,barOpacity,labelSize,zOrder,newStyleSprite)
        local psSprite1 = CCSprite:createWithSpriteFrameName(spriteNamePro);
        if barOpacity then
            psSprite1:setOpacity(barOpacity)
        end
        local timerSprite = CCProgressTimer:create(psSprite1);
        timerSprite:setMidpoint(ccp(0,1));
        timerSprite:setBarChangeRate(ccp(1, 0));
        timerSprite:setType(kCCProgressTimerTypeBar);
        timerSprite:setTag(tagPro);
        timerSprite:setPosition(point);
        if scaleX==nil then
            scaleX=1
        end
        if scaleY==nil then
            scaleY=1
        end
        timerSprite:setScaleX(scaleX)
        timerSprite:setScaleY(scaleY)
        if zOrder==nil then
            zOrder = 2
        end
        node:addChild(timerSprite,zOrder)
        timerSprite:setPercentage(0) -- 设置初始百分比的值
        if labelSize==nil then
            labelSize = G_t11
        end
        if labelText~=nil then
            local label = GetTTFLabel(labelText,labelSize)
            label:setPosition(ccp(timerSprite:getContentSize().width/2,timerSprite:getContentSize().height/2))
            timerSprite:addChild(label,5)
            label:setTag(tagLabel)
            label:setScaleX(1/scaleX)
            label:setScaleY(1/scaleY)
            label:setColor(G_attributeColor)
        end
                
        if spriteNameBg~=nil then
            if newStyleSprite==nil then
                local loadingBk = CCSprite:createWithSpriteFrameName(spriteNameBg)
                loadingBk:setPosition(point)
                loadingBk:setTag(tagBg)
                loadingBk:setScaleX(scaleX)
                loadingBk:setScaleY(scaleY)
                node:addChild(loadingBk,zOrder-1)
            else
                local loadingBk1 = CCSprite:createWithSpriteFrameName(spriteNameBg)
                loadingBk1:setAnchorPoint(ccp(1,0.5))
                loadingBk1:setPosition(point)
                loadingBk1:setTag(tagBg)
                loadingBk1:setScaleX(scaleX)
                loadingBk1:setScaleY(scaleY)
                node:addChild(loadingBk1,zOrder-1)

                local loadingBk2 = CCSprite:createWithSpriteFrameName(spriteNameBg)
                loadingBk2:setFlipX(true)
                loadingBk2:setAnchorPoint(ccp(0,0.5))
                loadingBk2:setPosition(ccp(loadingBk1:getContentSize().width,loadingBk1:getContentSize().height/2))
                loadingBk1:addChild(loadingBk2)
            end
        end
        return timerSprite,psSprite1

end

function FormatNumber(number)
    if number==nil then
        return "0"
    end
    number=math.floor(number)
    local numLength = G_getNumberLength(number)
    local strNum = number .. ""

    if numLength>3 and numLength<=6 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^3))
        if numLength==6 then
            strNum = string.sub(strNum, 0, 3) .. "K"
        else
            strNum = string.sub(strNum, 0, 4) .. "K"
        end
    elseif numLength>6 and numLength<=9 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^6))
        if numLength==9 then
            strNum = string.sub(strNum, 0, 3) .. "M"
        else
            strNum = string.sub(strNum, 0, 4) .. "M"
        end
    elseif numLength>9 and numLength<=12 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^9))
        if numLength==12 then
            strNum = string.sub(strNum, 0, 3) .. "G"
        else
            strNum = string.sub(strNum, 0, 4) .. "G"
        end
    elseif numLength>12 and numLength<=15 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^12))
        if numLength==15 then
            strNum = string.sub(strNum, 0, 3) .. "T"
        else
            strNum = string.sub(strNum, 0, 4) .. "T"
        end
    elseif numLength>15 and numLength<18 then
        strNum = string.format("%."..(3-numLength%3).."f", number/(10^15))
        strNum = string.sub(strNum, 0, 4) .. "P"
    elseif numLength>=18 then
        strNum = string.format("%.0f", number/(10^15))
        strNum = strNum .. "P"
    end
    
    if numLength>3 then
        if string.sub(strNum, -2, -2)=="." then
            strNum = string.sub(strNum, 0, -3) .. string.sub(strNum, -1, -1)
        end
    end
    return strNum
end

--str是带%s的语言，value是替换%s的table类型的值{"20","10"}
function FormatLanguage(str,value)
    local strFormat = str
    if value and type(value)=="table" then
        for k,v in pairs(value) do
            strFormat = string.gsub(strFormat,"%%s",v,k)
        end
    end
    return strFormat
end

--取node的中心点
function getCenterPoint(node)
    local centerPoint = ccp(node:getContentSize().width/2,node:getContentSize().height/2)
    return centerPoint;
end

function G_match(str)
    local pattern = "[%'%.,:;*?~`!@#$%%%^&+=)(<{} %]%[/\"]"
    if (string.find(str,pattern)) then
        return true
    elseif (G_isEmojiCharacter(str)) then
        return true
    end
    return nil --string.find(str,pattern)
end
function G_isEmojiCharacter(newName)
    local len,limit = G_utf8len(newName)--utf8解码长度
    print("len....",len,limit)
    return limit
end
function G_utf8len(input,limitCharByteCount)
    local len = string.len(input)
    local left = len
    local cnt = 0
    local bl_out_limit = false
    local arr = {0,0xc0,0xe0,0xf0,0xf8,0xfc} --utf8可变字节特性
    while left ~= 0 do
        local tmp = string.byte(input,-left)
        local i = #arr
        while arr[i] do
            if tmp >= arr[i] then
                left = left - 1
                break
            end
            i = i - 1
        end
        if i > (limitCharByteCount or 3) then --大部分需要的字符都集中在3字节内,包括中文,超过3字节就直接过滤
            bl_out_limit = true
        end
        cnt = cnt + 1
    end
    return cnt,bl_out_limit
end

--封装按钮 selectNName:正常状态图片名字 selectSName:按下状态名字 selectDName:禁止点击名字 handler:调用方法 menuItemTag:menuitem的tag值 menuLabelText:menu上面文字 传nil为没有 labelsize:字体大小 lbTag:文本tag
function GetButtonItem(selectNName,selectSName,selectDName,handler,menuItemTag,menuLabelText,labelsize,lbTag,labelType,flipX,flipY,noGrayItem,textWidth)

    local selectN = CCSprite:createWithSpriteFrameName(selectNName)
    local selectS = CCSprite:createWithSpriteFrameName(selectSName)
    local selectD = noGrayItem==true and CCSprite:createWithSpriteFrameName(selectDName) or GraySprite:createWithSpriteFrameName(selectDName)
    if flipX==true then
        selectN:setFlipX(true)
        selectS:setFlipX(true)
        selectD:setFlipX(true)
    end
    if flipY==true then
        selectN:setFlipY(true)
        selectS:setFlipY(true)
        selectD:setFlipY(true)
    end

    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    if menuItemTag~=nil then
        menuItem3:setTag(menuItemTag)
    end
    
    local titleLb
    if menuLabelText~=nil then
        local fontSize = labelsize
        local fontColor
        if labelType then
            if labelType == 7 then
                fontSize,fontColor = 20,ccc3(205,253,255)
            elseif labelType == 8 then
                fontSize,fontColor = 24,ccc3(205,253,255)
            elseif labelType == 9 then
                fontSize,fontColor = 24,ccc3(150,31,14)
            elseif labelType == 10 then 
                fontSize,fontColor = 24,ccc3(255,255,255)
            elseif labelType == 11 then
                fontSize,fontColor = labelsize,ccc3(150,31,14)
            end
        end
        titleLb=GetTTFLabelWrap(menuLabelText,fontSize,CCSizeMake(textWidth or menuItem3:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
        if lbTag~=nil then
            titleLb:setTag(lbTag)
        end
        titleLb:setPosition(ccp(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height/2))
        menuItem3:addChild(titleLb,6)
        if fontColor then
            titleLb:setColor(fontColor)
        end
    end
    
    menuItem3:registerScriptTapHandler(handler)

    
    return menuItem3,titleLb;
end

function GetButtonItem2(selectNName,selectSName,selectDName,handler,menuItemTag,menuLabelText,labelsize,lbTag)

    local selectN = CCSprite:create(selectNName);
    local selectS = CCSprite:create(selectSName);
    local selectD = GraySprite:create(selectDName);
           
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD);
    if menuItemTag~=nil then
        menuItem3:setTag(menuItemTag)
    end
    
    
    if menuLabelText~=nil then
        
        local titleLb=GetTTFLabelWrap(menuLabelText,labelsize,CCSizeMake(menuItem3:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
        if lbTag~=nil then
            titleLb:setTag(lbTag)
        end
        titleLb:setPosition(ccp(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height/2))
        menuItem3:addChild(titleLb,6)

    end
    
    
    menuItem3:registerScriptTapHandler(handler)

    
    return menuItem3;
end

--封装按钮 borderSprite:边框精灵 selectNName:正常状态图片名字 handler:调用方法 menuItemTag:menuitem的tag值 blackHeaderName:底部加黑色条 blackRect:黑色条的rect menuLabelText:menu上面文字 传nil为没有 labelsize:字体大小 lbTag:文本tag
function GetButtonItem3(borderSprite,selectNName,handler,menuItemTag,whiteCoverName,whiteRect,blackHeaderName,blackRect,blackHeight)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- 按钮普通效果
    local selectN = CCSprite:create(selectNName)
    -- 按钮按下效果
    local selectS = CCSprite:create(selectNName)
    -- 不可点击效果
    local selectD = GraySprite:create(selectNName)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local function nilFunc()
    end
    -- 按下效果的白色遮罩层
    if whiteCoverName then
        -- 节省资源，在普通效果的图片上盖一层半透的白色背景，即为按下效果
        local selectS_up = LuaCCScale9Sprite:createWithSpriteFrameName(whiteCoverName,whiteRect,nilFunc)
        selectS_up:setContentSize(selectS:getContentSize())
        selectS_up:setPosition(getCenterPoint(selectS))
        selectS:addChild(selectS_up,9)
    end
    
    -- 生成按钮item
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)

    -- 如果需要加黑色的条
    if blackHeaderName then
        blackHeaderName = LuaCCScale9Sprite:createWithSpriteFrameName(blackHeaderName,blackRect,nilFunc)
        blackHeaderName:setContentSize(CCSizeMake(selectN:getContentSize().width,blackHeight))
        blackHeaderName:setAnchorPoint(ccp(0,0))
        blackHeaderName:setPosition(ccp(0,0))
        menuItem3:addChild(blackHeaderName,1)
    end

    if borderSprite then
        borderSprite:setPosition(getCenterPoint(menuItem3))
        menuItem3:addChild(borderSprite,10)
    end

    -- 如果有tag，则设置tag
    if menuItemTag~=nil then
        menuItem3:setTag(menuItemTag)
    end
    -- 如果有蚊子，则添加文字
    -- if menuLabelText~=nil then
    --     local titleLb=GetTTFLabelWrap(menuLabelText,labelsize,CCSizeMake(menuItem3:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    --     if lbTag~=nil then
    --         titleLb:setTag(lbTag)
    --     end
    --     titleLb:setPosition(ccp(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height/2))
    --     menuItem3:addChild(titleLb,6)
    -- end
    -- 按钮松开后，弹一下的动画
    local function buttonScaleFunc()
        local scaleToBig = CCScaleTo:create(0.1,0.95,0.95)
        local scaleToNomal = CCScaleTo:create(0.1,1,1)
        local callbackFunc = CCCallFuncN:create(handler)
        local acArr=CCArray:create()
        acArr:addObject(scaleToBig)
        acArr:addObject(scaleToNomal)
        acArr:addObject(callbackFunc)
        local seq = CCSequence:create(acArr)
        menuItem3:runAction(seq)
    end
    menuItem3:registerScriptTapHandler(buttonScaleFunc)
    return menuItem3;
end

-- 通用按钮，适用于按钮底图与中心图案分开时，
-- bgName1：正常状态的按钮底图
-- bgName2：按下状态的按钮底图
-- iconName：按钮中心图案
function GetButtonItem4(bgName1,bgName2,iconName,handler,iconScale,DefaultIsGray)

    local selectN = CCSprite:createWithSpriteFrameName(bgName1)
    local selectS = CCSprite:createWithSpriteFrameName(bgName2)
    local selectD = nil
    if DefaultIsGray==true then
        selectD = GraySprite:createWithSpriteFrameName(bgName2)
    else
        selectD = CCSprite:createWithSpriteFrameName(bgName2)
    end

    -- 按钮中间的图案
    if iconName then
        local iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(selectN))
        if iconScale then
            iconSp:setScale(iconScale)
        end
        selectN:addChild(iconSp,1)

        iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(selectS))
        if iconScale then
            iconSp:setScale(iconScale)
        end
        selectS:addChild(iconSp,1)

        iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(selectD))
        if iconScale then
            iconSp:setScale(iconScale)
        end
        selectD:addChild(iconSp,1)
    end
           
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    menuItem3:registerScriptTapHandler(handler)
    return menuItem3
end

-- 通用按钮，按下效果为遮罩一层纱布，纱布图片为png9格式
function GetButtonItem5(bgName,downName,downRect,handler,opacity)

    local selectN = CCSprite:createWithSpriteFrameName(bgName)

    local selectS = CCSprite:createWithSpriteFrameName(bgName)
    local downSp = LuaCCScale9Sprite:createWithSpriteFrameName(downName,downRect,function()end)
    downSp:setContentSize(selectS:getContentSize())
    downSp:setAnchorPoint(ccp(0.5,0.5))
    downSp:setPosition(getCenterPoint(selectS))
    if opacity then
        downSp:setOpacity(opacity)
    end
    selectS:addChild(downSp)

    local selectD = GraySprite:createWithSpriteFrameName(bgName)
           
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    if handler then
        menuItem3:registerScriptTapHandler(handler)
    end
    return menuItem3
end

-- 通用按钮，适用于只有一张图片的，按下效果为缩小
function GetButtonItem6(btnName,handler,btnText,textSize,textTag,textWidth,textPosType,noGray,textColor)

    local selectN = CCSprite:createWithSpriteFrameName(btnName)

    -- 按下效果为缩小
    local selectS = CCSprite:createWithSpriteFrameName(btnName)
    selectS:setScale(0.9)
    selectS:setPosition(selectS:getContentSize().width*0.05,selectS:getContentSize().height*0.05)

    local selectD = noGray == true and CCSprite:createWithSpriteFrameName(btnName) or GraySprite:createWithSpriteFrameName(btnName)
           
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    menuItem3:registerScriptTapHandler(handler)
    
    local btnLb
    if btnText then
        btnLb = GetTTFLabelWrap(btnText,textSize,CCSizeMake(textWidth or menuItem3:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        if textTag then
             btnLb:setTag(textTag)   
        end
        if textPosType==1 then
            btnLb:setAnchorPoint(ccp(0.5,1))
            btnLb:setPosition(menuItem3:getContentSize().width/2,0)
        else
            btnLb:setAnchorPoint(ccp(0.5,0.5))
            btnLb:setPosition(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height/2)
        end
        if textColor then
            btnLb:setColor(textColor)
        end
        menuItem3:addChild(btnLb)
    end

    return menuItem3,btnLb
end

-- 通用按钮，背景与图表分离，没有按下效果图，则按下效果为缩小
function GetButtonItem7(btnName,iconName,handler,iconScale)

    local spTb = {}
    local selectN = CCSprite:createWithSpriteFrameName(btnName)
    -- 按下效果为缩小
    local selectS = CCSprite:createWithSpriteFrameName(btnName)
    selectS:setScale(0.9)
    selectS:setPosition(selectS:getContentSize().width*0.05,selectS:getContentSize().height*0.05)
    local selectD = GraySprite:createWithSpriteFrameName(btnName)
    table.insert(spTb,selectN)
    table.insert(spTb,selectS)
    table.insert(spTb,selectD)
    for k,v in pairs(spTb) do
        local iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(v))
        v:addChild(iconSp,1)

        if iconScale then
            iconSp:setScale(iconScale)
        end
    end  
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    menuItem3:registerScriptTapHandler(handler)
    return menuItem3
end

-- 通用按钮，适用于只有一张图片的，按下效果为缩小
function GetButtonItem8(btnName,handler,btnText,textSize,textTag,textWidth)

    local selectN = CCSprite:createWithSpriteFrameName(btnName)
    selectN:setOpacity(78)
    -- 按下效果透明度30
    local selectS = CCSprite:createWithSpriteFrameName(btnName)
    selectS:setScale(0.9)
    selectS:setPosition(selectS:getContentSize().width*0.05,selectS:getContentSize().height*0.05)
    local selectD = CCSprite:createWithSpriteFrameName(btnName)
           
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    menuItem3:registerScriptTapHandler(handler)
    
    if btnText then
        local btnLb = GetTTFLabelWrap(btnText,textSize,CCSizeMake(textWidth or menuItem3:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        if textTag then
             btnLb:setTag(textTag)
        end
        btnLb:setAnchorPoint(ccp(0.5,0.5))
        btnLb:setPosition(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height/2)
        menuItem3:addChild(btnLb)
    end

    return menuItem3
end

-- 通用按钮，适用于按钮底图与中心图案分开时，
-- bgName1：正常状态的按钮底图
-- bgName2：按下状态的按钮底图
-- iconName：按钮中心图案(按下时改变透明度)
function GetButtonItem9(bgName1,bgName2,iconName,handler)

    local selectN = CCSprite:createWithSpriteFrameName(bgName1)
    local selectS = CCSprite:createWithSpriteFrameName(bgName2)
    local selectD = CCSprite:createWithSpriteFrameName(bgName2)

    if iconName then
        local iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(selectN))
        iconSp:setOpacity(155)
        selectN:addChild(iconSp,1)

        iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(selectS))
        selectS:addChild(iconSp,1)

        iconSp = CCSprite:createWithSpriteFrameName(iconName)
        iconSp:setPosition(getCenterPoint(selectD))
        selectD:addChild(iconSp,1)
    end
           
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    menuItem3:registerScriptTapHandler(handler)
    return menuItem3
end

--字符串替换方法 str1:目标字符 str2:需要替换的 str3:替换成
function G_stringGsub(str1,str2,str3)
    local str=nil
    str=(string.gsub(str1, str2, str3))
    return str
end
--取出第几个字符
function G_stringGetAt(str,i,j)
    local astring=string.sub(str,i,j)
    return astring
end

--时间换宝石
function TimeToGems(time)
    if time<0 then
        return 0
    end
   return math.ceil(time/60)
end

--充值提示面板
--gemsNum：需要购买的金币数量(needGems-playerVo.gems>0) needGems：进行这项操作需要金币数量
function GemsNotEnoughDialog(title,content,gemsNum,layerNumber,needGems,clickSureCallback,payFun)
    local layerNum=4
    if layerNumber then
        layerNum=layerNumber
    end
    if title==nil then
         title=getlocal("dialog_title_prompt")
    end
    if content==nil then
         content=getlocal("gemNotEnough",{needGems,playerVo.gems,gemsNum})
    end
    local function callBack() --充值
        if clickSureCallback then
            clickSureCallback()
        end
        vipVoApi:showRechargeDialog(layerNum,nil,payFun)
    end
    local tsD=smallDialog:new()
    tsD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,title,content,nil,layerNum)
end

function chatServerConnectSuccessHandler(data)
    if base then
        base.needLoginChatServer=true
    end
end

function chatMsgFromServer(data, sData)
    print("收到聊天消息", data, sData)
    local sData=sData or G_Json.decode(tostring(data))
    -- G_dayin(sData)
    if sData.type=="login" and sData.ret==0 then
        print("登陆聊天服务器成功")
        base.chatTime=base.serverTime
        chatVoApi:initChatTab2List()
    elseif sData.type=="list" then
        if sData.total and sData.channel then
            local type=sData.channel
            if sData.channel>1 then
                type=3
            end
            base.chatTotalNumTb[type]=sData.total
        end
        if SizeOfTable(sData.data)<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("chatNew_lb5"),30)
        else
            for k,v in pairs(sData.data) do
                if k==#sData.data then
                    v.content.overMore=true
                end
                v.content.isMore=true
                v.content.idx=k
                chatMsgFromServer(nil, v)
            end
        end
    elseif sData.type=="quit" and sData.ret==0 then
        print("登出聊天服务器成功")
    else
        if sData.ret==-101 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("whisper_not_exist"),true,8)
        else
            if G_checkShow3kModeBtn() == true then
                G_formatChatMsg_ohos(sData)
            else
                G_formatChatMsg(sData)
            end
        end
    end
end

function G_formatChatMsg(sData)
    if sData.content and sData.item and sData.item=="p5969" then
        if sData.content then
            sData.content.publicType=1
        end
        if base.chatTime<sData.content.ts then
            local noteData={}
            noteData.str=sData.content.message
            noteData.name=sData.content.name
            eventDispatcher:dispatchEvent("public.chat.addNote",noteData)
        end
    end
    local contentType
    if sData.content and sData.content.contentType then
        contentType=sData.content.contentType
    end
    local subType
    if sData.content and sData.content.subType then
        subType=sData.content.subType
    end
    
    if contentType and contentType<=3 then
        if base.ifChatTransOpen==1 and contentType==1 and tonumber(sData.sender)==playerVoApi:getUid() and sData.ts and sData.ts>base.logints then
            local contentData = sData.content
            if contentData then
                if contentData.subType == 1 then
                    if sData.channel == 1 then
                        chatVoApi:isExist(1,sData.sender,contentData.message,contentType,contentData.report,contentData.ts)--用来检查确认发出
                    else
                        chatVoApi:isExist(sData.channel,sData.sender,contentData.message,contentType,contentData.report,contentData.ts)--用来检查确认发出
                    end
                else
                    chatVoApi:isExist(contentData.subType,sData.sender,contentData.message,contentType,contentData.report,contentData.ts)--用来检查确认发出
                    chatVoApi:isExist(1,sData.sender,contentData.message,contentType,contentData.report,contentData.ts)--用来检查确认发出(世界界面)
                end
            end
            do return end
        end
        --{"type":"chat","sender":10000044,"nickname":"玩玩而已","reciver":0,"channel":1,"content":{"contentType":1,"level":7,"message":" ndndj","name":"玩玩而已","pic":2,"power":135,"rank":2,"subType":1,"uid":10000044},"ts":1383897559009}
        local isUpdate=chatVoApi:addChat(sData.channel,sData.sender,sData.sendername,sData.reciver,sData.recivername,sData.content,sData.ts)
        if isUpdate==true then
            if base.commonDialogOpened_WeakTb["chatDialog"]~=nil then
                base.commonDialogOpened_WeakTb["chatDialog"]:tick()
            elseif base.commonDialogOpened_WeakTb["chatDialogNew"]~=nil then
                base.commonDialogOpened_WeakTb["chatDialogNew"]:tick()
            else
                if chatVoApi:isMultiLanguage(1)==true then
                    local content=sData.content
                    local language=content.language
                    if language==nil or language=="" then
                        language="all"
                    end
                    chatVoApi:setNoNewData(1,language)
                else
                    chatVoApi:setNoNewData(1)
                end
                chatVoApi:setNoNewData(2)
                chatVoApi:setNoNewData(3)
            end
        end
    elseif contentType==4 then
        chatVoApi:updateGameData(sData.content,sData.channel)
    end
end

-- 存储待处理的聊天数据（鸿蒙系统用）
G_chatMsgQueue_ohos = nil
-- 鸿蒙系统 聊天数据处理需要走队列
function G_formatChatMsg_ohos(sData)
    if G_chatMsgQueue_ohos == nil then
        G_chatMsgQueue_ohos = {}
    end
    table.insert(G_chatMsgQueue_ohos, sData)
end

function G_formatChatMsgTick_ohos()
    if G_chatMsgQueue_ohos ~= nil then
        local data = G_chatMsgQueue_ohos[1]
        if data ~= nil then
            data = G_clone(data)
            table.remove(G_chatMsgQueue_ohos, 1)
            G_formatChatMsg(data)
        end
    end
end

function pushMsgFromServer(data)
    print("后台推来消息",data)
    local retTb=G_Json.decode(tostring(data))
    if retTb.ret and retTb.ret<0 then
        local function sureCallBackHandler()
            if retTb.ret==-137 then
                local ccsp=CCSprite:create()
                sceneGame:addChild(ccsp)
                ccsp:release()
                ccsp:release()
                do
                    return
                end
            end
        end
        local codeStr = "backstage"..RemoveFirstChar(retTb.ret)
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal(codeStr),nil,8,nil,sureCallBackHandler)
    end

    if retTb.cmd=="msg.event" then
            if retTb.data~=nil and retTb.data.ger_gemcost~=nil then
                G_sendGerEvent2("e3000", retTb.data.ger_gemcost)
            end
            if retTb.data~=nil and retTb.data.ger_alevel~=nil then
                G_sendGerEvent2("e3001", retTb.data.ger_alevel)
            end
           if  retTb.data~=nil and retTb.data.event~=nil then
                local eventData=retTb.data.event
                if eventData.m~=nil then
                    local etype=eventData.m
                    if etype~=3 then
                        G_updateEmailList(etype,nil,false)
                    end
                end
                if eventData.f==1 then
                    G_lastPushMsgFromServerTime=G_getCurDeviceMillTime()
                    G_SyncData()
                end
                if eventData.r==1 then
                    local flag=arenaReportVoApi:getFlag()
                    local function militaryGetlogCallback(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData.data and sData.data.userarenalog then
                                if flag==-1 then
                                    arenaReportVoApi:addReport(sData.data.userarenalog,false)
                                else
                                    arenaReportVoApi:addReport(sData.data.userarenalog)
                                    arenaReportVoApi:setFlag(0)
                                end
                            end
                        end
                    end
                    local minrid,maxrid=0,0
                    local isPage=nil
                    if flag~=-1 then
                        minrid,maxrid=arenaReportVoApi:getMinAndMaxRid()
                        if minrid>0 or maxrid>0 then
                            isPage=true
                        end
                    end
                    socketHelper:militaryGetlog(minrid,maxrid,isPage,militaryGetlogCallback,false)
                end
                if eventData.e and SizeOfTable(eventData.e)>0 then
                    expeditionVoApi:addReport({eventData.e})
                end
                --区域战有新战报
                if eventData.areawar then
                    localWarVoApi:setIsNewReport(1,0)
                    localWarVoApi:setIsNewReport(2,0)
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    if selfAlliance and selfAlliance.aid then
                        local aid=selfAlliance.aid
                        local params={playerVoApi:getUid()}
                        chatVoApi:sendUpdateMessage(23,params,aid+1)
                    end
                end
                -- 异星武器 护航战报更新
                if eventData.awattack~=nil then
                    alienWeaponTradeReportVoApi:setFlag(-1)
                    -- 护航任务刷新事件
                    eventDispatcher:dispatchEvent("alienWeapon.trade.request",eventData)
                end

                -- 抵抗叛军团长开启活动
                if eventData.defenemy~=nil then
                    eventDispatcher:dispatchEvent("defenceEnemy.openAc.request",eventData)
                end
            end
            if retTb.data~=nil and retTb.data.help~=nil then
                local fleetgoVo = dailyActivityVoApi:getActivityVo("fleetgo")
                if(fleetgoVo and fleetgoVo.isPlaying==true)then
                    fleetgoVo.needSyncData = true
                elseif base.pauseSync==true then
                else
                    G_SyncData()
                end
                local helpData=retTb.data.help
                if helpData and helpData.n then
                    local str=getlocal("alliance_help_helped_success",{helpData.n})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30,nil,true)
                end
                allianceHelpVoApi:setFlag(2,-1)
                allianceHelpVoApi:setFlag(3,-1)
            end
            if retTb.data~=nil and retTb.data.helpdel~=nil then
                local helpdel=retTb.data.helpdel
                if helpdel and helpdel.del then
                    local id=tonumber(helpdel.del)
                    allianceHelpVoApi:removeHelpData(1,id)
                    allianceHelpVoApi:removeHelpData(2,id)
                    allianceHelpVoApi:setFlag(1,0)
                    allianceHelpVoApi:setFlag(2,0)
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    if selfAlliance and selfAlliance.aid then
                        local aid=selfAlliance.aid
                        local params={uid=playerVoApi:getUid(),id=id}
                        chatVoApi:sendUpdateMessage(30,params,aid+1)
                    end
                end
            end

    elseif retTb.cmd=="msg.task" then --有任务完成
        G_lastPushMsgFromServerTime=G_getCurDeviceMillTime()
        base:checkServerData(data)
    elseif retTb.cmd=="msg.pay" then --支付
        vipVoApi:onPayment(retTb)
    elseif retTb.cmd=="alliance.memadd" then --军团成员增加
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        base:formatPlayerData(retTb)--军团成员增加的情况，去走format方法将成员加进去
        if retTb.data.alliance.alliance.members~=nil then
            for k,v in pairs(retTb.data.alliance.alliance.members) do

                for i,j in pairs(allianceApplicantVoApi:getApplicantTab()) do
                    if tonumber(v.uid)==tonumber(j.uid) then
                        --判断如果新加入成员为申请列表里的成员删除该条申请并刷新板子
                        allianceApplicantVoApi:deleteApplicantByUid(v.uid)
                        G_isRefreshAllianceApplicantTb=true
                    end


                end
                if tonumber(v.uid)==tonumber(playerVoApi:getUid()) then
                    --判断 新加入的成员为自己的时候去拉军团数据如果存在板子 关闭板子
                    local function getAlliacenCallback()
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance then
                            playerVoApi:setPlayerAid(selfAlliance.aid)  --重置公会id
                            playerVoApi:setPlayerIsATag(0)

                            local params = {allianceName=selfAlliance.name}
                            chatVoApi:sendUpdateMessage(7,params)
                            worldScene:updateAllianceName()
                            worldScene:addAllianceSp()
                            worldScene:changeAllianceSp()
                            --工会活动刷新数据
                            activityVoApi:updateAc("fbReward")
                            activityVoApi:updateAc("allianceLevel")
                            activityVoApi:updateAc("allianceFight")
                            --刷新军团资金招募活动数据
                            local vo = activityVoApi:getActivityVo("fundsRecruit")
                            if vo~=nil and activityVoApi:isStart(vo)==true then
                                local function updateCallback(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then
                                        acFundsRecruitVoApi:updateData(sData.data)
                                    end
                                end
                                socketHelper:activeFundsRecruit("updateTime",updateCallback)
                            end
                        end
                    end
                    if SizeOfTable(G_AllianceDialogTb)>0 then
                        for k,v in pairs(G_AllianceDialogTb) do
                            v:close()
                        end
                    end

                    allianceVoApi:removeApply()--清空请求
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_jiaruTip"),30)
                    base.allianceTime=nil
                    G_getAlliance(getAlliacenCallback)
                    allianceVoApi:clearRankAndGoodList()--清空军团列表
                    if serverWarTeamVoApi then
                        serverWarTeamVoApi:setWarInfoExpireTime(0)
                    end
                end


            end
        end
        G_isRefreshAllianceMemberTb=true

        if retTb.data.alliance.alliance.mTerritory then
            -- 军团海域刷新
            if base.allianceDomainSwitch==1 then
                local adPosX,adPosY= retTb.data.alliance.alliance.mTerritory[1],retTb.data.alliance.alliance.mTerritory[2]
                if adPosX and adPosY then
                    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=adPosX,y=adPosY}})
                end
            end
        end

    elseif retTb.cmd=="alliance.memupdate" then --军团成员信息更新
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        base:formatPlayerData(retTb)--军团成员信息改变的情况，去走format方法将成员信息更新
        G_isRefreshAllianceMemberTb=true
        for k,v in pairs(retTb.data.alliance.alliance.members) do
            if tonumber(v.uid)==tonumber(playerVoApi:getUid()) then
                if tonumber(v.role)==1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_beitibaTip"),30)
                elseif tonumber(v.role)==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_beijiangzhiTip"),30)
                elseif tonumber(v.role)==2 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_beitibatuanTip"),30)
                elseif tonumber(v.auth) == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("youhua_alliance_powerToKickOut2_tip"),30)
                elseif tonumber(v.auth) == 1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("youhua_alliance_powerToKickOut1_tip"),30)
                end
            end
        end
        eventDispatcher:dispatchEvent("alliance.memberInfo.change")
    elseif retTb.cmd=="alliance.memquit" then --军团成员信息更新
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        if retTb.data.alliance.alliance.members~=nil then
            for k,v in pairs(retTb.data.alliance.alliance.members) do
                if v.uid~=nil then
                    allianceMemberVoApi:deleteMemberByUid(v.uid)
                    if tonumber(v.uid)==tonumber(playerVoApi:getUid()) then
                        --如果删除的人是自己 关板子 谈tip 清空自己公会信息
                        if SizeOfTable(G_AllianceDialogTb)>0 then
                            for k,v in pairs(G_AllianceDialogTb) do
                                v:close()
                            end
                        end
                        local str=getlocal("alliance_tichuTip",{v.cName})
                        if tonumber(v.role)==1 then
                            str=getlocal("alliance_tichufuTip",{v.cName})
                        elseif tonumber(v.role)==2 then
                            str=getlocal("alliance_tichuTip",{v.cName})
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,30)
                        allianceVoApi:clear()--清空自己军团信息
                        allianceMemberVoApi:clear()--清空成员列表
                        allianceApplicantVoApi:clear()--清空
                        playerVoApi:clearAllianceData()
                        socketHelper:chatServerLogout()--聊天退出
                        allianceVoApi:clearRankAndGoodList()--清空军团列表
                        worldScene:removeAllianceSp()--删除同军团图标
                        worldScene:updateAllianceName()
                        --helpDefendVoApi:clear()--清空协防
                        --工会活动刷新数据
                        activityVoApi:updateAc("fbReward")
                        activityVoApi:updateAc("allianceLevel")
                        activityVoApi:updateAc("allianceFight")
                        if serverWarTeamVoApi then
                            serverWarTeamVoApi:setWarInfoExpireTime(0)
                        end
                        if chapterTaskVoApi then
                            chapterTaskVoApi:addTaskProgressByType("jq11")
                        end
                    end
                end
            end
        end
        G_isRefreshAllianceMemberTb=true

    
    elseif retTb.cmd=="alliance.requestadd" then --申请成员增加
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        base:formatPlayerData(retTb)--申请成员信息改变的情况，去走format方法将成员信息更新
        G_isRefreshAllianceApplicantTb=true
    
    elseif retTb.cmd=="alliance.requestdeny" then --申请成员减少
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        if retTb.data.alliance.alliance.requests~=nil then
            for k,v in pairs(retTb.data.alliance.alliance.requests) do
                if v.uid~=nil then
                    allianceApplicantVoApi:deleteApplicantByUid(v.uid)
                    if tonumber(v.uid)==tonumber(playerVoApi:getUid()) then
                        local aid=retTb.data.alliance.alliance.aid
                        if tonumber(playerVoApi:getPlayerAid())>0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_beijujueTip",{v.cName}),30)
                        end
                        allianceVoApi:removeApply(aid)
                    end
                end
            end
        end
        G_isRefreshAllianceApplicantTb=true

    elseif retTb.cmd=="alliance.update" then --军团成员信息更新
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        if(base.allianceFlagSwitch==1 and retTb.data.alliance~=nil and retTb.data.alliance.alliance~=nil and retTb.data.alliance.alliance.logo~=nil)then
            allianceFlagVoApi:allianceChangeFlagCallback(retTb.data.alliance.alliance.logo)
            worldScene:removeAllianceSp()
            worldScene:addAllianceSp()
            worldScene:changeAllianceSp()
        end
        base:formatPlayerData(retTb)--申请成员信息改变的情况，去走format方法将成员信息更新
    elseif retTb.cmd=="alliance.memimpeach" then --弹劾信息推送
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        base:formatPlayerData(retTb)--申请成员信息改变的情况，去走format方法将成员信息更新
        G_isRefreshAllianceMemberTb=true
        eventDispatcher:dispatchEvent("alliance.memberInfo.change")
    elseif retTb.cmd=="alliance.mempromotion" then --晋升信息推送
        if retTb.ts~=nil then
              base.allianceTime=retTb.ts;
        end
        base:formatPlayerData(retTb)--申请成员信息改变的情况，去走format方法将成员信息更新
        G_isRefreshAllianceMemberTb=true
        eventDispatcher:dispatchEvent("alliance.memberInfo.change")
    elseif retTb.cmd=="push.alliance.setResource" then --军团福利信息更新
        if retTb.data~=nil then
            allianceVoApi:formatSelfAllianceData(retTb.data)
        end
    elseif retTb.cmd=="msg.helpdefense" then --协防
        helpDefendVoApi:clear()
        helpDefendVoApi:formatData(retTb.data)
    elseif retTb.cmd=="msg.helptroops" then --去协防的部队
        if retTb.data~=nil then
            for k,v in pairs(retTb.data) do
                attackTankSoltVoApi:updateSlotByIdAndVo(k,v)
            end
        end
    elseif retTb.cmd=="active.change" then --活动
        if retTb.data~=nil then
            activityVoApi:updateVoByType(retTb.data)
        end
    elseif retTb.cmd == "active.allianceDinner.pushCheersRewards" then -- 军团宴会碰杯成功的奖励推送
        local acVo = activityVoApi:getActivityVo("allianceDinner")
        if acVo and activityVoApi:isStart(acVo) == true then
            acAllianceDinnerVoApi:cheerSuccessHandler(retTb.data)
        end
    elseif retTb.cmd == "active.allianceDinner.pushCheersApply" then
        local acVo = activityVoApi:getActivityVo("allianceDinner")
        if acVo and activityVoApi:isStart(acVo) == true then
            acAllianceDinnerVoApi:refreshCheerApply(retTb.data)
        end
    elseif retTb.cmd == "active.calls.push" then
        if retTb.data~=nil then
            activityVoApi:afterPushCallsData(retTb.data)
        end
    elseif retTb.cmd == "active.ylbd.invite" then -- 收到地图小怪分享
        if retTb.data~=nil then
            local mdata = retTb.data
            if acYlbdVoApi and mdata and mdata[5] and mdata[5] > base.serverTime then
                acYlbdVoApi:setLastShareTs(mdata[5])
            end
            if mdata[6] then
                worldBaseVoApi:addMapObj(mdata[6][1], mdata[6][2], G_landType_acYlbd, mdata[7][1])
            end
            eventDispatcher:dispatchEvent("acYlbd.bossInvite",retTb.data)
        end        
    elseif retTb.cmd == "active.shareHappiness.push" then -- 有福同享推送分享礼包
        if retTb.data~=nil then
            activityVoApi:shareHappinessAddGiftList(retTb.data)
        end
    elseif retTb.cmd=="alliance.challenge" then --军团副本信息更新
        allianceFubenVoApi:updateTank(retTb.data)
    --军团战报名
    elseif retTb.cmd=="alliance.memapplybattle" then
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if(selfAlliance and retTb.data.alliance.alliance.members and retTb.data.alliance.alliance.members[1])then
            selfAlliance.point=tonumber(retTb.data.alliance.alliance.members[1].point)
            allianceWarVoApi.targetCity=tonumber(retTb.data.alliance.alliance.members[1].areaid)
        end
    --新军团战报名
    elseif retTb.cmd=="alliancewarnew.memapplybattle" then
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if(selfAlliance and retTb.data.alliance.alliance.members and retTb.data.alliance.alliance.members[1])then
            selfAlliance.point=tonumber(retTb.data.alliance.alliance.members[1].point)
            allianceWar2VoApi.targetCity=tonumber(retTb.data.alliance.alliance.members[1].areaid)
        end
    --区域战报名,群雄争霸报名
    elseif retTb.cmd=="alliance.memapplyareabattle" or retTb.cmd=="alliance.memapplyareawarbattle" then
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if(selfAlliance and retTb.data.alliance.alliance.members and retTb.data.alliance.alliance.members[1])then
            selfAlliance.point=tonumber(retTb.data.alliance.alliance.members[1].point)
        end
        if retTb.cmd=="alliance.memapplyareawarbattle" then
            serverWarLocalVoApi:setSelfApplyData({apply_at=tonumber(retTb.ts)})
        end
    elseif retTb.cmd=="alliancewar.battle.push" then --军团战战斗
        base:formatPlayerData(retTb)
        G_isRefreshAllianceWar=true
        allianceWarRecordVoApi:setRFlag(-1)
        allianceWarRecordVoApi:setDFlag(-1)
        allianceWarRecordVoApi:setHasNew(true)
        --allianceWarRecordVoApi:setPersonMaxNum(allianceWarRecordVoApi:getPersonMaxNum()+1)
    elseif retTb.cmd=="alliancewarnew.battle.push" then --新军团战战斗
        base:formatPlayerData(retTb)
        allianceWar2VoApi:setCurHero(retTb)
        G_isRefreshAllianceWar=true
        allianceWar2RecordVoApi:setRFlag(-1)
        allianceWar2RecordVoApi:setDFlag(-1)
        allianceWar2RecordVoApi:setHasNew(true)
        allianceWar2RecordVoApi:setAFlag(-1)
        allianceWar2RecordVoApi:setAllianceHasNew(true)
        --allianceWar2RecordVoApi:setPersonMaxNum(allianceWarRecordVoApi:getPersonMaxNum()+1)
    elseif retTb.cmd=="alliancewar.regroup.push" then --军团战重新集结
        base:formatPlayerData(retTb)
        G_isRefreshAllianceWar=true
        allianceWarRecordVoApi:setRFlag(-1)
    elseif retTb.cmd=="alliancewarnew.regroup.push" then --新军团战重新集结
        base:formatPlayerData(retTb)
        G_isRefreshAllianceWar=true
        allianceWar2RecordVoApi:setRFlag(-1)
        allianceWar2RecordVoApi:setAFlag(-1)
    elseif retTb.cmd=="alliance.memupqueue" or retTb.cmd=="alliance.memreadybatte" then --军团战成员参战和上下阵成员
        base:formatPlayerData(retTb)
        if retTb.data~=nil then
            if retTb.data.alliance and retTb.data.alliance.alliance then
                allianceWarVoApi:updateBattleMem(retTb.data.alliance.alliance)
            end
        end
    elseif retTb.cmd=="alliance.buyshop.push" then      --有其他成员购买了军团商店的商品
        if(retTb.data and retTb.data.alliancebuyshoppush)then
            allianceShopVoApi:otherPlayerBuyItem(retTb.data.alliancebuyshoppush.id,retTb.data.alliancebuyshoppush.slot)
        end
    elseif retTb.cmd=="alliancewar.over.push" then --军团战结束
        G_isRefreshGetpoint=false
        allianceWarVoApi:setIsEnd(true)
        G_updateEmailList(1,nil,false)
        allianceWarRecordVoApi:setDFlag(-1)
        allianceWarVoApi:setCityInfoExpire(nil)

        local function getbattlelogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.alog then
                    allianceWarRecordVoApi:formatResultData(sData.data.alog)
                    base.pauseSync=false
                    G_SyncData()
                    if (G_AllianceWarDialogTb["allianceWarDialog"] or G_AllianceWarDialogTb["allianceWarOverviewDialog"]) and battleScene.isBattleing==false then
                        local isVictory=allianceWarRecordVoApi:isVictory()
                        local params={}
                        local function callback(tag,object)
                        end
                        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                        allianceSmallDialog:showWarResultDialog("PanelHeaderPopup.png",CCSizeMake(600,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),isVictory,callback,true,7,params)
                    end
                    allianceWarVoApi:setPoint(allianceWarRecordVoApi.redPoint,allianceWarRecordVoApi.bluePoint)
                end
            end

        end
        local type=2
        local selfAlliance = allianceVoApi:getSelfAlliance()
        local aid=selfAlliance.aid
        local uid=playerVoApi:getUid()
        local warid=allianceWarVoApi.warid
        -- print("aid",aid)
        -- print("uid",uid)
        -- print("warid",warid)
        if warid and warid>0 then
            socketHelper:allianceGetbattlelog(warid,type,aid,uid,nil,nil,getbattlelogCallback)
        end
        base.allianceTime=nil
        G_getAlliance()
    elseif retTb.cmd=="alliancewarnew.over.push" then --新军团战结束
        G_isRefreshGetpoint=false
        allianceWar2VoApi:setIsEnd(true)
        G_updateEmailList(1,nil,false)
        allianceWar2RecordVoApi:setDFlag(-1)
        allianceWar2VoApi:setCityInfoExpire(nil)

        local function getbattlelogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.alog then
                    allianceWar2RecordVoApi:formatResultData(sData.data.alog)
                    base.pauseSync=false
                    G_SyncData()
                    if (G_AllianceWarDialogTb["allianceWar2Dialog"] or G_AllianceWarDialogTb["allianceWar2OverviewDialog"]) and battleScene.isBattleing==false then
                        allianceWar2VoApi:showResultDialog()
                    else
                        allianceWar2VoApi:setIsShowResult(true)
                    end
                    allianceWar2VoApi:setPoint(allianceWar2RecordVoApi.redPoint,allianceWar2RecordVoApi.bluePoint)
                end
            end
        end
        local type=2
        local selfAlliance = allianceVoApi:getSelfAlliance()
        local aid=selfAlliance.aid
        local uid=playerVoApi:getUid()
        local warid=allianceWar2VoApi.warid
        -- print("aid",aid)
        -- print("uid",uid)
        -- print("warid",warid)
        if warid and warid>0 then
            socketHelper:alliancewarnewGetbattlelog(warid,type,aid,uid,nil,nil,getbattlelogCallback)
        end
        base.allianceTime=nil
        G_getAlliance()
    elseif retTb.cmd=="userfc.change.push" then     --玩家战斗力发生变化
        if(retTb.data and retTb.data.fc)then
            local oldFc = playerVoApi:getPlayerPower()
            -- 播放战斗力变化动画
            if oldFc and retTb.data.fc then
                G_showNumberChange(oldFc,retTb.data.fc)
            end
            playerVoApi:setPlayerPower(retTb.data.fc)
            eventDispatcher:dispatchEvent("user.power.change",retTb.data.fc)

            G_sendGerEvent("e2000")
        end
    elseif retTb.cmd=="pay.addprops.push" then --360币购买成功
        if retTb.ret==0 then
            local cpid=retTb.data.pid

            bagVoApi:addBag(tonumber(RemoveFirstChar(cpid)),1)
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("buyPropPrompt",{getlocal(propCfg[retTb.data.pid].name)}),nil,20)
        end
    elseif retTb.cmd=="pay.addnewplatprops.push" then --应用宝领取奖励成功
        if retTb.data and retTb.data.props then
            local reward = retTb.data.props
            local rewardStr=getlocal("daily_lotto_tip_10")
            local i = 1
            for k,v in pairs(reward) do
                --local id = Split(k,"p")[2]
                print(k,v)
                bagVoApi:addBag(tonumber(RemoveFirstChar(k)),tonumber(v))
                local nameStr=getlocal(propCfg[k].name)
                if i==SizeOfTable(reward) then
                    rewardStr = rewardStr .. nameStr .. " x" .. v
                else
                    rewardStr = rewardStr .. nameStr .. " x" .. v .. ","
                end
                i=i+1
            end

            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),rewardStr,nil,20)

            -- if rewardStr then
            --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr,28)
            -- end
        end
    elseif retTb.cmd=="hero.feat" then
        if(retTb.data)then
            heroVoApi:dealWithServerPush("feat",retTb.data)
        end
    elseif retTb.cmd=="areawarserver.battle.push" then
        if(localWarFightVoApi and localWarFightVoApi.receiveServerPush)then
            localWarFightVoApi:receiveServerPush(retTb.data.areaWarserver)
        end
    elseif retTb.cmd=="areawar.job" then --区域战设置官职推送
        if retTb.data then
            if base.localWarSwitch==1 and localWarVoApi and localWarVoApi.setSelfOffice then
                localWarVoApi:setSelfOffice(retTb.data)
            end
        end
    elseif retTb.cmd=="alien.resource.push" then --异星科技资源
        if retTb.data then
            alienTechVoApi:setTechData(retTb.data)
            alienTechVoApi:setResFlag(0)
        end
    elseif retTb.cmd=="alient.givegift.push" then --异星科技收到礼物
        -- if retTb.data then
            alienTechVoApi:receiveGift(retTb)
        -- end
    elseif retTb.cmd=="shipFormation.buyGift" then --舰队编制直购推送
        if retTb.data then
            shipFormationVoApi:receiveGift(retTb.data)
        end
    elseif retTb.cmd=="rewardcenter.upnum.push" then --奖励中心推送奖励数
        if retTb.data and retTb.data.total and rewardCenterVoApi then
            rewardCenterVoApi:setNewNum(tonumber(retTb.data.total))
        end    
        if retTb.data and retTb.data.rtime and rewardCenterVoApi then
            print("---------------dmj----------checkcodeNum")
            rewardCenterVoApi:setRtime(retTb.data.rtime)
        end
    elseif retTb.cmd=="user.ban.push" then
        local function sureCallBackHandler()
            base.banDialog=false
            base:changeServer()
        end
        base.banDialog=true
        if math.abs(retTb.bannedInfo[2]-retTb.bannedInfo[1])>=365*24*60*60 then
        local reasonStr
        if(tonumber(retTb.bannedInfo[3])==0)then
            if(retTb.bannedInfo[4])then
                reasonStr=retTb.bannedInfo[4]
            else
                reasonStr=getlocal("ban_reason1")
            end
        else
            reasonStr=getlocal("ban_reason" .. (retTb.bannedInfo[3] or 1))
        end
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),reasonStr,nil,8,nil,sureCallBackHandler)
        else
        banSmallDialog:showBanInfo("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),retTb.bannedInfo,nil,10,{nil,G_ColorRed,G_ColorRed},sureCallBackHandler)
        end
    elseif retTb.cmd=="userwar.push" then
        if(dimensionalWarFightVoApi and dimensionalWarFightVoApi.receiveServerPush)then
            dimensionalWarFightVoApi:receiveServerPush(retTb.data)
        end
    elseif retTb.cmd=="msg.sequip" then -- 推送超级装备出征状态
        if retTb.data and retTb.data.sequip then
            if superEquipVoApi and superEquipVoApi.initData then
                superEquipVoApi:initData(retTb.data.sequip)
            end
        end
    elseif retTb.cmd=="msg.aitroops" then -- 推送AI出征状态
        if retTb.data and retTb.data.aitroop and type(retTb.data.aitroop) == "table" and retTb.data.aitroop.stats then
            if AITroopsFleetVoApi then
                AITroopsFleetVoApi:updateVo(retTb.data)
            end
        end
    elseif retTb.cmd=="msg.airship" then -- 推送战争飞艇出征状态
        if retTb.data and retTb.data.airship and type(retTb.data.airship) == "table" and retTb.data.airship.stats then
            if warAirShipVoApi then
                warAirShipVoApi:initData(retTb.data.airship)
            end
        end
    elseif retTb.cmd=="worldlvl.change" then --世界等级发生变化，同步
        if base.wl==1 then
            -- print("世界等级发生变化，同步")
            local params={}
            if retTb.data.lvl then
                playerVoApi:setWorldLv(retTb.data.lvl)
                params.wl=retTb.data.lvl
            end
            if retTb.data.exp then
                playerVoApi:setCurWorldExp(retTb.data.exp)
                params.exp=retTb.data.exp
            end
            chatVoApi:sendUpdateMessage(38,params)
        end
     elseif retTb.cmd=="map.change" then --地图矿点数据发生变化，同步
        -- print("地图矿点数据发生变化")
        if retTb.data and retTb.data.exp and retTb.data.mid and retTb.data.x and retTb.data.y then
            local mineExp=retTb.data.exp
            local mid=retTb.data.mid
            local mineX=retTb.data.x
            local mineY=retTb.data.y
            worldBaseVoApi:updateMineData(mid,mineX,mineY,mineExp)
            worldBaseVoApi:setRefreshMineFlag(true)
            --地图数据发生变化后通知全服玩家更新自己地图数据
            local params={mid=mid,mineX=mineX,mineY=mineY,mineExp=mineExp}
            chatVoApi:sendUpdateMessage(36,params)
        end
        --击杀叛军推送
        if retTb.data.rfname and retTb.data.kill_at and retTb.data.lvl and retTb.data.dieid then
            local uid=playerVoApi:getUid()
            local dieid=retTb.data.dieid
            local level=retTb.data.lvl
            local rebelID=retTb.data.rfname
            local kill_at=retTb.data.kill_at
            local x,y=retTb.data.x,retTb.data.y
            local place={x,y}
            local arr=Split(dieid,"-")
            local mid,expireTs=tonumber(arr[1]),tonumber(arr[2])
            local rebelLeftLife=0
            local rebelInfo={mid=mid,rebelLeftLife=rebelLeftLife,place=place,rebelID=rebelID,level=level}
            local params={uid=uid,rebelInfo=rebelInfo}
            chatVoApi:sendUpdateMessage(40,params,1)
        elseif retTb.data.anneal then
            local heroTrialData=retTb.data.anneal
            if heroTrialData and heroTrialData.mid then
                --这里把加速攻击目标点的数据转化成叛军的格式，这样的话在处理同步信息的时候就不用重写了
                local params={uid=playerVoApi:getUid(),rebelInfo={mid=heroTrialData.mid,rebelLeftLife=heroTrialData.annealLeftLife,place=heroTrialData.place,level=heroTrialData.level}}
                chatVoApi:sendUpdateMessage(40,params,1)
            end
        elseif retTb.data.invader then
            local invaderData = retTb.data
            local baseVo=worldBaseVoApi:getBaseVo(retTb.data.x,retTb.data.y)
            if baseVo and baseVo.type==100 then
                baseVo.hp=0
                if worldScene.clayer~=nil then
                    worldScene:worldBaseTick()
                end
                worldBaseVoApi:removeBaseVo(baseVo.x,baseVo.y)
            end
            if invaderData.dead then
                invaderVoApi:updateKilledEnemy(invaderData.dead)
            end
        elseif retTb.data.monster==1 then -- 通知其他人移除异星怪兽
            local params = retTb.data
            params.uid = playerVoApi:getUid()
            -- 异星怪兽等级限制
            if retTb.data and (retTb.data.monsterMaxLv or retTb.data.monsterlv) then
                alienMonsterVoApi:syncMonsterLevelMax(retTb.data)
            end
            -- 狂暴海兽等级限制
            if retTb.data and retTb.data.exmonsterlv then
                alienMonsterVoApi:setCanAttackMonsterLv_kbhs(retTb.data.exmonsterlv)
            end
            chatVoApi:sendUpdateMessage(58,params,1)
        elseif retTb.data.ylbd == 1 or retTb.data.ybtz == 1 then -- 银龙部队小怪被击杀 || 佣兵挑战小怪被击杀
            local params = retTb.data
            params.uid = playerVoApi:getUid() -- 击杀者uid

            local baseVo = worldBaseVoApi:getBaseVo(params.x, params.y)

            local removeFlag = false
            if baseVo then
                if (baseVo.type == G_landType_acYlbd and params.isDie and params.isDie <= 0 and retTb.data.ylbd == 1) then
                    removeFlag = true
                elseif (baseVo.type == G_landType_YbtzMonster and retTb.data.ybtz == 1) then
                    removeFlag = true
                end
            end
            if removeFlag == true then
                worldBaseVoApi:setMonsterIsKill(baseVo.x, baseVo.y)
                if worldScene.clayer ~= nil then
                    worldScene:worldBaseTick()
                end
                worldBaseVoApi:removeBaseVo(baseVo.x, baseVo.y)
            end
            chatVoApi:sendUpdateMessage(171, params, 1)
        elseif retTb.data.ybtz == 2 then -- 佣兵挑战Boss被击杀（血量变成0）
            local params = retTb.data
            if params.pos and type(params.pos) == "table" then
                for k, v in pairs(params.pos) do
                    local baseVo = worldBaseVoApi:getBaseVo(v[1], v[2])
                    if baseVo and baseVo.type == G_landType_YbtzBoss and params.protect then
                        worldBaseVoApi:setBaseExpireTime(v[1], v[2], params.protect)
                    end
                end
                if worldScene.clayer ~= nil then
                    worldScene:worldBaseTick()
                end
            end
        end

    elseif retTb.cmd=="push.cron.attack" then --攻击叛军推送
        local uid=playerVoApi:getUid()
        local rebelData=retTb.data.rebelInfo
        if rebelData and rebelData.mid then
            local mid=rebelData.mid
            local rebelLeftLife=rebelData.rebelLeftLife
            local place=rebelData.place
            local rebelID=rebelData.rebelID
            local level=rebelData.level
            local rebelInfo={mid=mid,rebelLeftLife=rebelLeftLife,place=place,rebelID=rebelID,level=level}
            local params={uid=uid,rebelInfo=rebelInfo}
            chatVoApi:sendUpdateMessage(40,params,1)
        end 
    elseif retTb.cmd=="userkillrace.push" then -- 夺海奇兵 段位变化推送
        local pushData=retTb.data.userkillrace
        if pushData and pushData.grade and pushData.queue then
            if killRaceVoApi then
                local oldGrade = killRaceVoApi:getNowGrade()
                local oldQueue = killRaceVoApi:getNowQueue()
                -- 先同步数据
                killRaceVoApi:setGradeAndQueue(pushData.grade,pushData.queue)
                -- 触发段位变化提示面板
                killRaceVoApi:gradeChangeHandler(1,oldGrade,oldQueue,pushData.grade,pushData.queue)
            end
        end
    elseif retTb.cmd=="allianceshare.gift" then
        if acAllianceshareVoApi then
            local vo=acAllianceshareVoApi:getAcVo()
            local info=retTb.data.ginfo
            local cost=vo.infoTb[info.item].cost
            local sendStr=getlocal("ac_allianceshare_lab12",{cost})
            local params=playerVoApi:getPlayerDataForChatMsg(3,2,sendStr)
            params.allianceshare=info.sender
            params.allianceshareTs=vo.et
            params.sendStr=sendStr
            params.playerId=info.sender
            params.id=info.id
            params.goldNum=cost
            local aid=playerVoApi:getPlayerAid()
            if aid~=0 then
                chatVoApi:sendChatMessage(aid+1,playerVoApi:getUid(),playerVoApi:getPlayerName(),0,sendStr,params)
            end

            if acAllianceshareVoApi then
                acAllianceshareVoApi.isFlash=true
            end

            -- local senderName=playerVoApi:getPlayerName()
            -- local params = playerVoApi:getPlayerDataForChatMsg(3,2,"chatContent")
            -- local aid=playerVoApi:getPlayerAid()
            -- chatVoApi:sendChatMessage(aid+1,"sender",senderName,0,"",params)
        end
    elseif retTb.cmd=="alliancegift.rewardsFlag" then -- 军团礼物有可领取礼物
        if allianceGiftVoApi then
            local data = retTb.data.rewardsFlag
            local flag = 0
            if retTb.data and retTb.data.rewardsFlag then
                flag = retTb.data.rewardsFlag
            end
            allianceGiftVoApi:setRewardFlag(flag)
        end
    elseif retTb.cmd=="push.territory.seawar" then
        if allianceDomainVoApi:getDomainWarStatus()==2 then
            if retTb.data.dwEnemyFlag==1 then
                allianceDomainVoApi:setEnemyShowFlag(true)
            else
                allianceDomainVoApi:setEnemyShowFlag(false)
            end
        end
    elseif retTb.cmd=="msg.plane" then -- 推送飞机出征状态
        if retTb.data and retTb.data.plane then
            if planeVoApi and planeVoApi.initData then
                planeVoApi:initData(retTb.data)
                eventDispatcher:dispatchEvent("plane.expedition.refresh")
            end
        end
    elseif retTb.cmd=="avt.change" then --成就系统有成就完成的推送
        if retTb.data.achievement and achievementVoApi and achievementVoApi:isOpen()==1 then --成就数据
            achievementVoApi:onAvtFinished(retTb.data)
        end
    elseif retTb.cmd=="alliance.lockSkill" and retTb.data~=nil and allianceSkillVoApi then
        allianceSkillVoApi:setSkillLock(retTb.data.lockedSkills)
    elseif retTb.cmd=="active.ryml" then
        if retTb.data and retTb.data.alien then
            alienTechVoApi:setTechData(retTb.data.alien)
            alienTechVoApi:setResFlag(0)
        end
        base:formatPlayerData(retTb)
    elseif retTb.cmd=="push.boatrace.trick" and retTb.data~=nil and boatRaceVoApi then
        boatRaceVoApi:troubleHandler(retTb.data)
    elseif retTb.cmd=="msg.chaptertask" and retTb.data and chapterTaskVoApi then --剧情任务进度增加
        chapterTaskVoApi:updateTaskPrpgress(retTb.data)
    elseif retTb.cmd=="push.unionDrill.operate" and retTb.data~=nil and unionDrillVoApi then
        unionDrillVoApi:recivePushOperate(retTb.data)
    elseif retTb.cmd=="msg.hero" then -- 推送将领出征状态
        if retTb.data and retTb.data.hero then
            if heroVoApi and heroVoApi.init then
                heroVoApi:init(retTb.data.hero)
            end
        end
    --elseif retTb.cmd=="cron.cmps.pushFlag" and retTb.data~=nil and retTb.data.pushFlag~=nil and fightCompensateVoApi and retTb.data.pushFlag == 1 then
    elseif retTb.cmd=="cron.cmps" and retTb.data~=nil and retTb.data.pushFlag~=nil and fightCompensateVoApi and retTb.data.pushFlag == 1 then
        fightCompensateVoApi:setRewardState(1)
    elseif retTb.cmd=="msg.lldj.task.push" then --历练对决任务奖励推送
        FormatItem2(retTb.data.reward, true)
    elseif retTb.cmd == "mechagame.change" then -- 机甲领地玩法资源状态发生变化
        if retTb.data and retTb.data.mechagame then
            mechaGameVoApi:initSelfDomainData(retTb.data.mechagame)
        end
        eventDispatcher:dispatchEvent("mechaGame.res.change", retTb)
    elseif retTb.cmd=="msg.mecha" then -- 机甲出征状态同步
        if retTb.data and retTb.data.mecha then
            mechaVoApi:initData(retTb.data.mecha)
        end
    elseif retTb.cmd=="tradeWar.opt.push" then -- 机甲出征状态同步
        if allianceVoApi:isHasAlliance() then
            tradeWarVoApi:sendChatBySelft()
        end
    end
end

function pushMsgFromServer2(data)
    print("后台socket2推来消息",data)
    local retTb=G_Json.decode(tostring(data))
    if retTb.cmd=="acrossserver.battle.push" then --军团跨服战推送
        if(retTb.data and retTb.data.acrossserver)then
            serverWarTeamFightVoApi:receiveServerPush(retTb.data.acrossserver)
        end
    elseif retTb.cmd=="areateamwarserver.battle.push"then
        if(serverWarLocalFightVoApi and serverWarLocalFightVoApi.receiveServerPush)then
            serverWarLocalFightVoApi:receiveServerPush(retTb.data.areaWarserver)
        end
    elseif retTb.cmd=="seawarserver.battle.push" then
        if acHhzfVoApi and acHhzfVoApi.messagePush then
            acHhzfVoApi:messagePush(retTb.data)
        end
    elseif retTb.cmd=="seawarserver.battle" then
        if acHhzfVoApi and acHhzfVoApi.refreshSlotList then
            acHhzfVoApi:refreshSlotList()
            G_setCache("ac_hhzf_fight_log_redTip", "1")
        end
    end
end

function buyFromStoreSuccess(str)

  if G_getPayment()=="" and G_getPaymentUid()=="" then
    G_setPayment(str)
    G_setPaymentUid(playerVoApi:getUid())
  end

    local function callback(fn,data)
        local success=base:checkServerData(data)
        if success==true then
        end
    end
  local key = G_savePayment(str)
  socketHelper:userPayment(str,1,callback,key)
end

--appstore补单 存储
function G_savePayment(str)
    local zoneId=tostring(base.curZoneID)
    local gameUid=tostring(playerVoApi:getUid())
    local time=tostring(base.serverTime)
    local key=tostring(gameUid.."_"..zoneId.."_"..time) --生成一个订单号key
    local returnKey=tostring(gameUid.."_"..zoneId.."_"..time)
    CCUserDefault:sharedUserDefault():setStringForKey(key,str)
    CCUserDefault:sharedUserDefault():flush()

    local oriderKey=CCUserDefault:sharedUserDefault():getStringForKey("orderkey");
    if oriderKey~="" then
        key=oriderKey.."rayjoy"..key
    end

    CCUserDefault:sharedUserDefault():setStringForKey("orderkey",key)
    
    local strkey=CCUserDefault:sharedUserDefault():getStringForKey("orderkey");
    print("strkey=",strkey)
    
    return returnKey

end

--appstore补单 发送
function G_sendPayment()
   if base.lastSendPayTime==0 then
        base.lastSendPayTime=base.serverTime
   end
   --CCUserDefault:sharedUserDefault():setStringForKey("orderkey","");
   local keys=CCUserDefault:sharedUserDefault():getStringForKey("orderkey");
   --print("keys=",keys)
   if keys~="" and keys~="rayjoy" then
       local keysTb=Split(keys,"rayjoy")
       --print("keysTb",keysTb,"SizeOfTable",SizeOfTable(keysTb))
       if keysTb==nil or SizeOfTable(keysTb)==0 then
            do
                return
            end
       end
       for k,v in pairs(keysTb) do
           local uid =Split(v,"_")[1]
           local zoneid=Split(v,"_")[2]
           if tostring(playerVoApi:getUid())==uid and zoneid==tostring(base.curZoneID) then
              local orderId=CCUserDefault:sharedUserDefault():getStringForKey(v);
              --发送 orderId
              if base.serverTime-base.lastSendPayTime>=25 and base.sendPayTimes>0 then

                    base.lastSendPayTime=base.serverTime;
                    base.sendPayTimes=base.sendPayTimes-1;
                    local function callback(fn,data)
                        local success=base:checkServerData(data)
                        if success==true then
                        end
                    end

                    socketHelper:userPayment(orderId,1,callback,v)
                    
              end

           end
       end
    end

end
function G_removePayment(key)
    CCUserDefault:sharedUserDefault():setStringForKey(key,"")
    CCUserDefault:sharedUserDefault():flush()
    local keys=CCUserDefault:sharedUserDefault():getStringForKey("orderkey");
    local keysTb=Split(keys,"rayjoy")
    for k,v in pairs(keysTb) do
        if key==v then
            table.remove(keysTb,k)
        end
    end
    for k,v in pairs(keysTb) do
        print("y移除掉之后---keysTb",k,v)
    end
    local keysStr=""
    for k,v in pairs(keysTb) do
        if v~=nil and v~="" then
            keysStr=keysStr.."rayjoy"..v
        end
    end
    CCUserDefault:sharedUserDefault():setStringForKey("orderkey",keysStr)
    CCUserDefault:sharedUserDefault():flush()
    local uuu=CCUserDefault:sharedUserDefault():getStringForKey("orderkey");
    print("总订单------uuukeys=",uuu)

end

function SetServerTime(addTime)
    if CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")==1 then
        SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
    end
    --[[
    if base~=nil and base.serverTime~=nil then
        --base.serverTime=base.serverTime+addTime
        base.lastEnterBackGroundTimeSpan=addTime
    end
    if loginScene~=nil and loginScene.loginSuccess==true then

        if socketHelper~=nil then
            global.tickIndex=0
            global.needSync=true
        end
    end
    ]]
end
--深度克隆
function G_clone(object)
    local lookup_table = {}
    local function _copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for key, value in pairs(object) do
            new_table[_copy(key)] = _copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return _copy(object)
end
function RemoveFirstChar(str)
    return string.sub(str,2)
end

--resetVolume 是否重置音量
function PlayEffect(src,resetVolume)
    if resetVolume == nil then
        resetVolume = true
    end

    
    -- 如果是点击音效，400毫秒内不重复播放
    if src==audioCfg.mouseClick then
        if   G_getCurDeviceMillTime()-G_lastClickAudioTime <400 then
            do
                return 
            end
        end
        G_lastClickAudioTime=G_getCurDeviceMillTime()
    end

    local effectSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_effectSetting")
    if effectSetting==2 or effectSetting > 100 then
        if resetVolume == true then
            local volumeValue = 100
            if effectSetting >= 100 then
                volumeValue = effectSetting - 100
            end
            volumeValue = volumeValue/100
            if SimpleAudioEngine:sharedEngine():getEffectsVolume() ~= volumeValue then
                SimpleAudioEngine:sharedEngine():setEffectsVolume(volumeValue)
            end
        end
        local effectPath = CCFileUtils:sharedFileUtils():fullPathForFilename(src)
        return SimpleAudioEngine:sharedEngine():playEffect(effectPath)
    end
end
function PlayBackGroundEffect(src)
    local musicSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_musicSetting")
    if musicSetting==2 or musicSetting > 100 then
        local volumeValue = 100
        if musicSetting >= 100 then
            volumeValue = musicSetting - 100
        end
        volumeValue = volumeValue/100
        SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(volumeValue)

        PlayBackGroundEffectJust(src)
        -- SimpleAudioEngine:sharedEngine():setBackgroundMusicVolume(0.5)
    end
end
function PlayBackGroundEffectJust(src)
    local newSrc = src
    if G_isPlayYearNewMusic()==true then
        if newSrc==audioCfg.backGround then
            newSrc = audioCfg.backGround2
        elseif newSrc==audioCfg.battleGround then
            newSrc = audioCfg.battleGround2
        end
    end
    local effectPath = CCFileUtils:sharedFileUtils():fullPathForFilename(newSrc)
    SimpleAudioEngine:sharedEngine():playBackgroundMusic(effectPath,true)
end

function StopBackGroundMusic()
    SimpleAudioEngine:sharedEngine():stopBackgroundMusic(true)
end
--涂装ID 和战舰ID的对应关系地方
function GetTankOrderByTankId(tid)

    local tankIdTb={[20153]=20153,[20154]=20154,[10044]=10044,[10103]=10103,[10054]=10054,[10064]=10064,[10074]=10074,[99990]=99990,[99997]=99997,[99998]=99998,[99999]=99999,[10083]=10083,[10094]=10094,[10114]=10114,[10124]=10124,[55555]=55555,[55556]=55556}
    local tankIdTb3={[10043]=23,[10053]=28,[10063]=33,[10073]=38,[10082]=42,[10093]=43,[10113]=44,[10123]=45,[10163]=10163,[10164]=10164,[10165]=10165,}
    local tankIdTb6={[10006]=60,[10016]=61,[10026]=62,[10036]=63,[10007]=70,[10017]=71,[10027]=72,[10037]=73,[10045]=74,[10075]=75,[10084]=76,[20155]=77,[10095]=78,[20055]=79,[20065]=80,[20115]=81,[20125]=82,[10008]=10008,[10018]=10018,[10028]=10028,[10038]=10038}
    if tankIdTb[tid]~=nil then
        do
            return tankIdTb[tid]
        end
    end

    if tankIdTb3[tid]~=nil then
        do
            return tankIdTb3[tid]
        end
    end

    if tankIdTb6[tid]~=nil then
        do
            return tankIdTb6[tid]
        end
    end

    if tid>=10001 and tid<=10005 then
         do
            return tid-10000
         end
    elseif tid>=10011 and tid<=10015 then
         do
            return 5+tid-10010
         end
    elseif tid>=10021 and tid<=10025 then
         do
            return 10+tid-10020
         end
    elseif tid>=10031 and tid<=10035 then
         do
            return 15+tid-10030
         end
    end
    return -1
end
function GetTidByTankOrder(type)

    local tankIdTb={[20153]=20153,[20154]=20154,[10044]=10044,[10103]=10103,[10054]=10054,[10064]=10064,[10074]=10074,[99990]=99990,[99997]=99997,[99998]=99998,[99999]=99999,[10083]=10083,[10094]=10094,[10114]=10114,[10124]=10124}
    local tankIdTb3={[23]=10043,[28]=10053,[33]=10063,[38]=10073,[42]=10082,[43]=10093,[44]=10113,[45]=10123,[10163]=10163,[10164]=10164,[10165]=10165,}
    local tankIdTb6 = {[60]=10006,[61]=10016,[62]=10026,[63]=10036,[70]=10007,[71]=10017,[72]=10027,[73]=10037,[74]=10045,[75]=10075,[76]=10084,[77]=20155,[78]=10095,[79]=20055,[80]=20065,[81]=20115,[82]=20125,[10008]=10008,[10018]=10018,[10028]=10028,[10038]=10038}
    if tankIdTb[type]~=nil then
        do
            return tankIdTb[type]
        end
    end
    if tankIdTb3[type]~=nil then
        do
            return tankIdTb3[type]
        end
    end
    if tankIdTb6[type]~=nil then
        do
            return tankIdTb6[type]
        end
    end
    if type>=1 and type<=5 then
        do
            return type+10000
        end
    elseif type>=6 and type<=10 then
        do
            return type+10000+5
        end
    elseif type>=11 and type<=15 then
        do
            return type+10000+10
        end
    elseif type>=16 and type<=20 then
        do
            return type+10000+15
        end
    end

    return -1
end

--根据坦克id取坦克带炮管的图片
function G_getTankPic(tid,callback,tag)
    if tid and tonumber(tid) then
        tid=tonumber(tid)
        local orderId=GetTankOrderByTankId(tid)
        local strtank="t"..orderId.."_3.png"
        local function clickHandler(object,name,tag)
            if callback then
                callback(tag)
            end
        end
        local tankSp =LuaCCSprite:createWithSpriteFrameName(strtank,clickHandler)
        if tag then
            tankSp:setTag(tag)
        end
        if tankCfg[tid].type~="8" and tid~=10063 then --突击虎比较特殊
           --[[ local strtank1="t"..orderId.."_1_1.png"
            local tankSp1=CCSprite:createWithSpriteFrameName(strtank1)
            if tankSp1~=nil then
                tankSp1:setPosition(getCenterPoint(tankSp))
                tankSp:addChild(tankSp1)
            end--]]
        end
        return tankSp
    end
    return nil
end

-- 判断文字的字符数
function G_utfstrlen(str,isAddNum)
    local len = #str;
    local left = len;
    local cnt = 0;
    local arr={0,0xc0,0xe0,0xf0,0xf8,0xfc};
    while left ~= 0 do
        local tmp=string.byte(str,-left);
        local i=#arr;
        while arr[i] do
            if tmp>=arr[i] then 
                left=left-i;
                break;
            end
            i=i-1;
        end
        if isAddNum then
            if tmp>=192 and G_curPlatName()~="21" and  G_curPlatName()~="androidarab" then
                cnt=cnt+2;
            else
                cnt=cnt+1;
            end
        else
            cnt=cnt+1;
        end
    end
    return cnt;
end

--格式化奖励 multiple -- 奖励数量倍数
function FormatItem(data,includeZore,sortByIndex,multiple)
    if includeZore==nil then
        includeZore=true
    end
    local formatData={} 
    local num--不再初始化为0，支持区间取值
    local name=""
    local pic=""
    local desc=""
    local id=0
    local index=0
    local eType=""
    local noUseIdx=0 --无用的index 只是占位
    local iconbg=""
	local equipId
    local mPic
    local descParam
    local spShow = 0 --团结礼包新加 底部彩条颜色
    local isflash=nil -- 大奖动画标识
    local isOnly = 0 -- 是否只拥有一个
    local mul = multiple or 1
    if data then
        for k,v in pairs(data) do
            if v and type(v)=="table" then
                for m,n in pairs(v) do
                    if m~=nil and n~=nil then
                        local key,type1,num=m,k,n
                        local extend
                        if type(n)=="table" then
                            isflash=nil
                            spShow = 0 
                            isOnly = 0
                            for i,j in pairs(n) do
                                if i=="index" then
                                    index=j
                                elseif i=="isflash" or i =="isF" then
                                    isflash=j
                                elseif i == "spShow" then
                                    spShow = j
                                elseif i == "isOnly" then
                                    isOnly = j
                                elseif i == "extend" then --用于需求扩展使用的字段
                                    extend = j
                                else
                                    key=i
                                    num=j
                                end
                            end
                        end
                        if num == nil then
                            num = 0
                        end
                        if key~="index" and key~="isflash" then
                            if sortByIndex then
                                name,pic,desc,id,noUseIdx,eType,equipId,iconbg,mPic,descParam=getItem(key,type1,num)
                            else
                                name,pic,desc,id,index,eType,equipId,iconbg,mPic,descParam=getItem(key,type1,num)
                            end
                            if name and name~="" then
                                if includeZore==false then
                                    if num>0 then
                                        --index=index+1
                                        table.insert(formatData,{name=name,num=num*mul,pic=pic,desc=desc,id=id,type=k,index=index,key=key,eType=eType,equipId=equipId,iconbg=iconbg,isflash=isflash,mPic=mPic, spShow = spShow, isOnly = isOnly, descParam=descParam, extend = extend})
                                    end
                                else
                                    local showNum
                                    if type(num)=="table" and SizeOfTable(num) == 2 then
                                        showNum = getlocal("heroTrial_rewardArea",{num[1]*mul,num[2]*mul}) 
                                    else
                                        showNum=num*mul
                                    end
                                    --index=index+1
                                    table.insert(formatData,{name=name,num=showNum,pic=pic,desc=desc,id=id,type=k,index=index,key=key,eType=eType,equipId=equipId,iconbg=iconbg,isflash=isflash,mPic=mPic, spShow = spShow, isOnly = isOnly, descParam=descParam ,extend = extend})
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if formatData and SizeOfTable(formatData)>0 then
        local function sortAsc(a, b)
            if sortByIndex then
                if a.index and b.index and tonumber(a.index) and tonumber(b.index) then
                    return a.index < b.index
                end
            else
                if a.type==b.type then
                    if a.index and b.index and tonumber(a.index) and tonumber(b.index) then
                        return a.index < b.index
                    end
                end
            end
            return false
        end
        table.sort(formatData,sortAsc)
    end
    return formatData
end
function getItem(key,type,num)
    local name=""
    local pic=""
    local desc=""
    local id=0
    local index=0
    local eType=""
    local equipId
    local iconbg=""
    local mpic
    local descParam={} -- 描述传参
    if type=="u" then                       --资源,人物属性
        --[[
        award_1="铁矿",
        award_2="铝矿",
        award_3="钛矿",
        award_4="石油",
        award_5="稀土",
        award_6="经验",
        award_7="宝石",
        award_10="声望",
        ]]
        if key=="r1" then
            name=getlocal("award_1")
            pic="resourse_normal_metal.png"
            desc="resourse_r1_desc"
            index=1
        elseif key=="r2" then
            name=getlocal("award_2")
            pic="resourse_normal_oil.png"
            desc="resourse_r2_desc"
            index=2
        elseif key=="r3" then
            name=getlocal("award_3")
            pic="resourse_normal_silicon.png"
            desc="resourse_r3_desc"
            index=3
        elseif key=="r4" then
            name=getlocal("award_4")
            pic="resourse_normal_uranium.png"
            desc="resourse_r4_desc"
            index=4
        elseif key=="gold" then
            name=getlocal("award_5")
            pic="resourse_normal_gold.png"
            desc="resourse_gold_desc"
            index=5
        elseif key=="gem" or key=="gems" then
            name=getlocal("award_7")
            pic="resourse_normal_gem.png"
            index=6
            desc="gems_desc"
            iconbg="iconBg_blue.png"
        elseif key=="exp" then
            name=getlocal("award_6")
            pic="player_exp.png"
            index=7
            desc="exp_desc"
        elseif key=="honors" then
            name=getlocal("award_10")
            pic="Icon_prestige.png"
            index=8
            desc="honors_desc"
        elseif key=="energy" then
            name=getlocal("energy")
            pic="energyIcon.png"
            index=9
            desc="energy_desc"
        elseif key=="vippoint" then
            name=getlocal("vipPoint_name")
            pic="vipPoint.png"
            index=10
            desc="vipPoint_desc"
        end
    elseif type=="p" then                   --物品
        if string.find(key,"props_p") ~=nil then -- 一种特殊的道具奖励形式 "props_p6087", "props_"这个子串要截掉
            id=tonumber(string.sub(key,string.len("props_p")+1))
        else
            id=tonumber(key) or tonumber(RemoveFirstChar(key))
        end
        if id then
            local pid="p"..id
            local prop=propCfg[pid]
            if prop then
                if prop.Aid then
                    equipId=prop.Aid
                end
                if prop.useGetRebate then
                    local mPrice,gold,mType = G_getPriceBySection(prop.useGetRebate[1])
                    local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
                    if G_isKakao()==true then
                        priceStr =getlocal("buyGemsPrice2",{mPrice,mType})
                    end
                    name=getlocal("ac_nyx_prop_name",{priceStr})
                    desc=getlocal("ac_nyx_prop_desc",{prop.useGetRebate[2] * 100})
                else
                    name=getlocal(prop.name)
                    desc=prop.description
                end
                pic=prop.icon
                if prop.iconDe and G_isGermony() == true then
                    pic=prop.iconDe
                end
                if id == 7305 and G_isGermony() == true then -- 德国和国内两套名字、描述
                    name=getlocal("sample_prop_name_"..id.."_DE")
                    desc=getlocal("sample_prop_des_"..id.."_DE")
                end
                iconbg=prop.iconbg
            end
        end
    elseif type=="o" then                   --坦克
        id=tonumber(key) or tonumber(RemoveFirstChar(key))
        if id then
            local tank=tankCfg[id]
            if tank then
                name=getlocal(tank.name)
                pic=tank.icon
                desc=tank.description
            end
            if id == 10008 or id == 10018 or id == 10028 or id == 10038 then
                desc=getlocal(tank.description, {tank.carryResource})
            end
        end
    elseif type=="a" then                   --公会
        if key=="aexp" then
            name=getlocal("alliance_scene_exp")
            -- pic="item_xunzhang_02.png"
            pic="alliance_icon.png"
            index=10
        elseif key=="point" then
            name=getlocal("alliance_funds")
            pic="icon_alliance_gem.png"
            index=11
        end
    elseif type=="e" then                   --配件和配件碎片
        eType=string.sub(key,1,1)
        local item
        if eType=="a" then
            item=accessoryCfg.aCfg[key]
        elseif eType=="f" then
            item=accessoryCfg.fragmentCfg[key]
        elseif eType=="p" then
            item=accessoryCfg.propCfg[key]
            pic=item.icon
            if item.iconBg ~= nil then
                iconbg=item.iconBg
            end
        end
        id=key
        name=getlocal(item.name)
        desc=item.desc
        if item.iconBg ~= nil then
            iconbg=item.iconBg
        end
    elseif type=="c" then
        id=tonumber(key) or tonumber(RemoveFirstChar(key))
        local item
        require "luascript/script/config/gameconfig/challengeTechCfg"
        if challengeTechCfg then
            item=challengeTechCfg[key]
        end
        if item then
            pic=item.icon
            name=item.name
            desc=item.description
        end
    elseif type=="h" then
        id=tonumber(key) or tonumber(RemoveFirstChar(key))
        eType=string.sub(key,1,1)
        local item
        if eType=="h" then
            item=heroListCfg[key]
            name=getlocal(item.heroName)
            desc=item.heroDes
        elseif eType=="s" then
            item=heroListCfg["h"..id]
            name=getlocal("heroSoul",{getlocal(item.heroName)})
            desc = "hero_virtual_desc"
            if heroListCfg and item then
                local heroName = getlocal(item.heroName)
                if item.fusion and item.fusion.soul and item.fusionId and item.fusion.soul[item.fusionId] then
                    local num = item.fusion.soul[item.fusionId]
                    desc=getlocal("hero_virtual_desc",{num,heroName})
                end
            end
        elseif eType=="e" then
            item={heroIcon="hero_exp.png"}
            name=getlocal("hero_exp_name")
            desc="hero_exp_desc"
            iconbg="equipBg_blue.png"
        elseif eType=="j" then --将领副官
            name=getlocal(heroAdjutantVoApi:getAdjutantName(key))
        end
        if item then
            pic=item.heroIcon
        end
    elseif type=="r" then
        if alienTechCfg then
            local item=alienTechCfg.resource[key]
            pic=item.icon
            name=getlocal(item.name)
            desc=item.desc
            iconbg=item.iconbg
            index=tonumber(RemoveFirstChar(key))+6
        end
    elseif type=="chdl" then
        name=getlocal("ac_chdl_item_name")
        desc="ac_chdl_item_desc"
        pic="ac_chdl_itemIcon.png"
        iconbg="Icon_BG.png"
    elseif type=="jhxg" then
        pic="acJhxg_item.png"
        name=getlocal("ac_bsmz_item_name")
        desc=getlocal("ac_bsmz_item_desc")
    -- elseif type=="se" then
    --     -- local itemCfg = superEquipVoApi:getEquipCfgById(key)
    --     pic="superEquip_icon_"..key..".png"
    --     name=superEquipVoApi:getEquipName(key)
    --     desc="superEquip_des_"..key
    --     print("getItem: ",pic,name,desc)
    elseif type=="se" or type=="se2" then
        local equipCfg = superEquipVoApi:getEquipCfgById(key)
            --超级装备
            local iconId = key
            iconId = superEquipVoApi:getEquipIconId(iconId)
            name = superEquipVoApi:getEquipName(iconId)
            -- desc="superEquip_des_"..iconId
            desc = "superEquip_desc"
            pic = "superEquip_icon_"..iconId..".png"
            iconbg = "blueBg.png"
            
            if equipCfg.master == nil then
                local starNum = equipCfg.color
                if starNum==1 then
                    iconbg="greenBg.png"
                elseif starNum ==2 then
                    iconbg="greenBg.png"
                elseif starNum ==3 then
                    iconbg="blueBg.png"
                elseif starNum ==4 then
                    iconbg="purpleBg.png"
                elseif starNum ==5 then
                    iconbg="orangeBg.png"
                elseif starNum ==6 then
                    iconbg="redBg.png"
                end
            end
            -- print(11111)
            -- print(starNum)
            -- item={name=nameStr,desc="desc",id=key,iconbg=iconbg,pic=pic}
    elseif type=="f" then                   --装备升级需要的经验

        if key=="e1" or key=="e2" or key=="e3" then
            pic="icon_exp_"..key..".png"
            name=getlocal("sample_prop_name_"..key)
            desc="sample_prop_des_"..key
        end    
    elseif type=="m" then  -- 军事演习  竞技勋章
        name=getlocal("shamBattle_medal")
        pic="icon_medal_sports.png"
        desc="shamBattle_medal_des"
        iconbg="equipBg_blue.png"
    elseif type=="n" then  -- 远征 远征积分 
        name=getlocal("expedition_medal")
        pic="expeditionPoint.png"
        desc="expeditionShopInfo"
        iconbg="equipBg_blue.png"
    elseif type=="concharge" then
        name="name"
    elseif type=="t" then        
        --糖果
        for i=1,4 do
            if key =="t"..i then
                name =getlocal("activity_sweettrouble_seed_"..i)
                pic ="sweetNew_"..i..".png"
                desc ="activity_sweettrouble_seed_desc_"..i
                id = i
                equipId =key
                if key =="t1" then
                    iconbg="greenBg.png"
                elseif key =="t2" then
                    iconbg="blueBg.png"
                elseif key =="t3" then
                    iconbg="purpleBg.png"
                elseif key =="t4" then
                    iconbg="orangeBg.png"
                end
            end
        end
    elseif type=="hyhx" then        
        name=getlocal("ac_hyhx_item_name")
        pic="acHyhx_item.png"
        desc="ac_hyhx_item_desc"
        iconbg="Icon_BG.png"
    elseif type=="unitepower" then
        if key=="unitepower_a1" then
            name=getlocal("ac_unitepower_jf_zj_name")
            desc="ac_unitepower_jf_zj_desc"
            pic="acup_jf_zj.png"
        elseif key=="unitepower_a2" then
            name=getlocal("ac_unitepower_jf_jt_name")
            desc="ac_unitepower_jf_jt_desc"
            pic="acup_jf_jt.png"
        end
        iconbg="iconBg_blue.png"
    elseif type=="laborday" then
        name =getlocal("dimensionalWar_help_title5")
        pic ="acLaborday_jf.png"
        desc ="dimensionalWar_help_title5_des"
    elseif type=="mlqk" then
        for i=1,1 do
            if key =="mlqk_a"..i then
                name =getlocal("ac_Mlqk_tab2_item_name"..i)
                pic ="ac_mlqk_item.png"
                desc ="ac_Mlqk_tab2_item_desc"..i
            end
        end
        iconbg="blueBg.png"
    elseif type=="jtzg" then
        for i=1,2 do
            if key =="jtzg_a"..i then
                name =getlocal("ac_jtzg_item_name"..i)
                pic ="ac_jtzg_a"..i..".png"
                desc ="ac_jtzg_item_desc"..i
            end
        end
        iconbg="iconBg_blue.png"
    elseif type=="foolday" then
        for i=1,4 do
            if key =="foolday_a"..i then
                name =getlocal("foolday_name_a"..i)
                pic ="ac_yrj_icon"..i..".png"
                desc ="foolday_desc_a"..i
            end
        end
    elseif type=="hlddp" then
        name=getlocal("ac_hlddp_lb8")
        desc=""
        local type=string.sub(key,1,1)
        local nm=string.sub(key,2)
        local xx,xx2=acHlddpVoApi:getSpByNum(nm,function()end,type=="a" and 0 or 1)
        pic=xx2
    elseif type=="zjdz" then
        pic ="aczjdz_jf.png"
        name=getlocal("ac_zjdz_lab8")
    elseif type=="ryml" then
        pic ="ac_ryml_icon.png"
        iconbg="blueBg.png"
        name=getlocal("ac_ryml_item_name")
        desc="ac_ryml_item_desc"
        if key == "a1" then -- 荣耀密令经验
            pic = "propIcon_p6340.png"
            iconbg = "blueBg.png"
            name=getlocal("sample_prop_name_6340")
            desc="sample_prop_des_6340"
        end
    elseif type=="hqwy" then
        pic ="achdwy_icon.png"
        iconbg="blueBg.png"
        name=getlocal("ac_hqwy_item_name")
        desc="ac_hqwy_item_desc"

        local vo=activityVoApi:getActivityVo("hqwy")
        if vo and vo.version and (vo.version==3 or vo.version==7 or vo.version==8) then
            name=getlocal("ac_hqwy_item_name_v2")
        elseif vo and vo.version and vo.version == 19 then
            name=getlocal("ac_hqwy_item_name_v3")
            desc="ac_hqwy_item_desc_v3"
        end
    elseif type=="cjps" then
        -- pic ="item_chunjiepansheng_icon.png"
        -- iconbg="blueBg.png"
        -- name=getlocal("sample_prop_name_973")
        -- desc="sample_prop_des_973"

        local vo=activityVoApi:getActivityVo("chunjiepansheng")
        if vo and vo.version and (vo.version==6 or vo.version==7) then
            pic ="item_chunjiepansheng_icon2.png"
            iconbg="purpleBg.png"
            name=getlocal("ac_chunjiepansheng_item_name")
            desc="ac_chunjiepansheng_item_desc"
        end
    elseif type=="cypw" then
        if key=="p1" then
            pic ="acCypw_icon1.png"
            iconbg="blueBg.png"
            name=getlocal("ac_cypw_item_name1")
            desc="ac_cypw_item_desc1"
        else
            pic ="acCypw_icon2.png"
            iconbg="blueBg.png"
            name=getlocal("ac_cypw_item_name2")
            desc="ac_cypw_item_desc2"
        end

    elseif type=="syzs" then
        pic ="ac_syzs_item.png"
        iconbg="blueBg.png"
        name=getlocal("ac_syzs_item_name")
        desc="ac_syzs_item_desc"
    elseif type=="qshy" then
        local subKey=string.sub(key,-2)
        pic = "qshy_"..subKey..".png"
        iconbg="blueBg.png"
        name=getlocal("ac_qshy_item_name_"..subKey)
        desc="ac_qshy_item_desc_"..subKey
    elseif type=="fgql" then
        if key=="p1" then
            name=getlocal("ac_fgql_p1_name")
            desc="ac_fgql_p1_desc"
            pic="acFgql_boxIcon.png"
            iconbg="purpleBg.png"
        elseif key=="p2" then
            name=getlocal("ac_fgql_p2_name")
            desc="ac_fgql_p2_desc"
            pic="acFgql_giftIcon.png"
            iconbg="blueBg.png"
        end
    elseif type=="aiky" then
        if key=="p1" then
            name=getlocal("ac_ainlt_item_name")
            desc="ac_ainlt_item_desc"
            pic="purpleBg.png"
            iconbg="purpleBg.png"
        end
    elseif type=="at" then
        if key=="exp" then
            local cfg=aiTroopsCfg.item[key]
            name=getlocal(cfg.name)
            desc=cfg.desc
            pic=cfg.icon
            iconbg="iconBg_blue.png"
        else
            local subKey=string.sub(key,1,1)
            if subKey=="a" then
                local obj=AT_getCfgById(nil, key)
                pic=obj.icon
                iconbg="ai_item_bkg"..obj.cfg.quality..".jpg"
                name=getlocal(obj.name)
                desc=obj.desc
            elseif subKey=="f" then
                local cfg=aiTroopsCfg.fragment[key]
                local iconCfg=aiTroopsCfg.levelList[cfg.iconIdx]
                name=getlocal(cfg.name)
                desc=cfg.desc
                pic=iconCfg.icon
                iconbg="ai_item_bkg"..cfg.quality..".jpg"
            elseif subKey=="p" then
                local cfg=aiTroopsCfg.item[key]
                name=getlocal(cfg.name)
                desc=cfg.desc
                pic=cfg.icon
                iconbg=cfg.iconbg
            else
                name="noFind.."..key
                desc=name
                pic="blueBg.png"
                -- iconbg="blueBg.png"
            end
        end
    elseif type=="bjx" then
        local bkgStrTb={"greenBg.png", "blueBg.png", "purpleBg.png"}
        local nameStrTb={"superEquip_tab_title_3", "superEquip_tab_title_4", "superEquip_tab_title_5"}
        for i=1,3 do
            if key =="bjx"..i then
                iconbg=bkgStrTb[i]
                pic="newUI_bjx_icon.png"
                local colorName=getlocal(nameStrTb[i])
                name=getlocal("newUI_bjx_name1", {colorName})
                desc=getlocal("newUI_bjx_desc1", {colorName})
            elseif key =="bjx"..i..i then
                iconbg=bkgStrTb[i]
                pic="newUI_bjx_icon.png"
                local colorName=getlocal(nameStrTb[i])
                name=getlocal("newUI_bjx_name2", {colorName})
                desc=getlocal("newUI_bjx_desc2", {colorName})
                mpic="newUI_suiPian.png"
            end
        end
    elseif type=="wsjkh" then
        --糖果
        for i=1,4 do
            if key =="wsjkh_a"..i then
                name =getlocal("ac_wsjkh_item_name"..i)
                pic ="sweetNew_"..i..".png"
                desc ="ac_wsjkh_item_desc"..i
                id = i
                if key =="wsjkh_a1" then
                    iconbg="iconBg_green.png"
                elseif key =="wsjkh_a2" then
                    iconbg="iconBg_blue.png"
                elseif key =="wsjkh_a3" then
                    iconbg="iconBg_purple.png"
                elseif key =="wsjkh_a4" then
                    iconbg="iconBg_orange.png"
                end
            end
        end
    elseif type=="hglx" then
        local uiVersion = acHglxVoApi:getUiVersion()
        for i=1,5 do
            if key =="hglx_a"..i then
                name =getlocal("ac_hglx_item_name"..i)
                if uiVersion == 2 or uiVersion == 3 then
                    pic="ac_hglx_bullet"..i..i.."_2.png"
                else
                    pic ="ac_hglx_bullet"..i..i..".png"
                end
                desc ="ac_hglx_item_desc"..i
                if key =="hglx_a1" then
                    iconbg="blueBg.png"
                elseif key =="hglx_a2" then
                    iconbg="blueBg.png"
                elseif key =="hglx_a3" then
                    iconbg="blueBg.png"
                elseif key =="hglx_a4" then
                    iconbg="orangeBg.png"
                elseif key =="hglx_a5" then
                    iconbg="orangeBg.png"
                end
            end
        end
    elseif type=="nlgc" then
        name=getlocal("ac_nlgc_item_name")
        pic="ac_nlgc_item_icon.png"
        desc="ac_nlgc_item_desc"
        iconbg="iconBg_blue.png"
    elseif type=="flzb" then
        name=getlocal("prop_flzb_name")
        pic="acFlzb_itemIcon.png"
        desc="prop_flzb_desc"
        iconbg="iconBg_blue.png"
    elseif type=="jqqf" then 
        for i=1,2 do
            if key=="jqqf_a"..i then
                name =getlocal("ac_jqqf_item_name"..i)
                pic ="acjjqf_item"..i..".png"
                desc ="ac_jqqf_item_desc"..i 
                iconbg="blueBg.png"
                local vo=activityVoApi:getActivityVo("jqqf")
                if vo and vo.appear and vo.appear>1 then
                    pic = "acjjqf_item"..i.."_v"..vo.appear..".png"
                end
            end
        end
    elseif type=="jhsr" then
        name=getlocal("ac_jhsr_titck_name")
        pic="acjhsr_tick.png"
        desc="ac_jhsr_titck_desc"
        iconbg="blueBg.png"
    elseif type=="qgjz" then
        local vo=activityVoApi:getActivityVo("qgjz")
        if vo and vo.appear and vo.appear>1 and vo.appear ~= 3 then
            local wordVer = vo.appear
            if vo.appear == 6 then
                wordVer = 5
            end

            name=getlocal("ac_qgjz_item_name_v"..wordVer)
            desc="ac_qgjz_item_desc_v"..wordVer
            pic="ac_qgjz_item_v"..vo.appear..".png"
            if vo.appear == 5 then
                pic="ac_qgjz_item_v4.png"
            elseif vo.appear >= 6 then
                iconbg="iconBg_blue.png"
            end
        else
            name=getlocal("ac_qgjz_item_name")
            desc="ac_qgjz_item_desc"
            pic="ac_qgjz_item.png"
        end
        
        
        -- iconbg="blueBg.png"
    elseif type=="hzdl" then
        name=getlocal("ac_hzdl_item_name")
        desc="ac_hzdl_item_desc"
        pic="acHzdl_itemIcon.png"--"ac_hzdl_item_icon.png"
        iconbg="blueBg.png"
    elseif type=="cpem" then
        for i=1,4 do
            if key =="cpem_a"..i then
                name =getlocal("ac_cpem_item_name"..i)
                pic ="ac_cpem_item"..i..".png"
                desc ="ac_cpem_item_desc"..i
            end
        end
    elseif type=="lphm" then
        local vo=activityVoApi:getActivityVo("lphm")
        for i=1,3 do
            if key =="lphm_a"..i then
                name =getlocal("ac_lphm_item_name"..i)
                pic ="ac_lphm_item"..i..".png"

                if vo and vo.taskShow then
                    local cfgxx=vo.taskShow[i]
                    local xxStr=""
                    for k,v in pairs(cfgxx.type) do
                       xxStr=xxStr..getlocal("ac_task_name_"..v)..","
                    end
                    desc =getlocal("ac_lphm_item_desc"..i)
                else
                    desc=name
                end
            end
        end
    elseif type=="jrhd" then
        for i=1,3 do
            if key =="jrhd_a"..i then
                name =getlocal("ac_jrhd_item_name"..i)
                pic ="ac_jrhd_item"..i..".png"
                desc ="ac_jrhd_item_desc"..i
                iconbg="iconBg_blue.png"
            end
        end
    elseif type=="nd" then
        if key =="nd_a1" then
            name =getlocal("ac_nationalday2018_item_name1")
            pic ="acNationalday2018_item2.png"
            desc ="ac_nationalday2018_item_desc1"
            iconbg="blueBg.png"
        elseif key =="nd_a2" then
            name =getlocal("ac_nationalday2018_item_name2")
            pic ="acNationalday2018_item1.png"
            desc ="ac_nationalday2018_item_desc2"
            iconbg="blueBg.png"
        end
    elseif type=="thank" then
        for i=1,3 do
            if key =="thank_a"..i then
                name =getlocal("ac_thanksgiving_item_name"..i)
                pic ="thank_icon_a"..i..".png"
                desc ="ac_thanksgiving_item_desc"..i
            end
        end
    elseif type=="luckybag" then
        for i=1,3 do
            if key =="luckybag_a"..i then
                name =getlocal("ac_luckybag_item_name"..i)
                pic ="acLuckybag_icon"..i..".png"
                desc ="ac_luckybag_item_desc"..i
            end
        end
    elseif type=="dresstree" then
        for i=1,3 do
            if key =="dresstree_a"..i then
                name =getlocal("ac_dresstree_item_name"..i)
                pic ="acDresstree_item"..i..".png"
                iconbg="iconBg_green.png"
                desc ="ac_dresstree_item_desc"..i
            end
        end
    elseif type=="aw" then
        name,pic,desc,iconbg = alienWeaponVoApi:getWeaponOrFragmentItem(key)
    elseif type=="am" then -- 装甲
        if key=="exp" then
            name=getlocal("armorMatrix_name_exp")
            pic="armorMatrixExp.png"
            desc="armorMatrix_desc_exp"
            iconbg="amIconBgBlue.png"
            if num then
                if num<1000 then
                    iconbg="amIconBgGreen.png"
                elseif num<=2000 then
                    iconbg="amIconBgBlue.png"
                elseif num<=5000 then
                    iconbg="amIconBgPurple.png"
                else
                    iconbg="amIconBgOrange.png"
                end
            end
        else
            local cfg=armorMatrixVoApi:getCfgByMid(key)
            pic="armorMatrix_"..cfg.part..".png"
            name= getlocal(cfg.name)
            desc=armorMatrixVoApi:getDescByMid(key)--cfg.desc
        end
    elseif type=="dsv" then
        for i=1,4 do
            if key =="t_t"..i or key=="t"..i then
                name = getlocal("ac_docksupervisor_lb"..i)
                pic = "acdsvr_icon"..i..".png"
                desc = "ac_docksupervisor_lb5"
                id = i
            end
        end
    elseif type=="beer" then
        for i=1,2 do
            if key == "t"..i then
                name = getlocal("ac_beerfestival_item_name_"..i)
                pic = "acBeerDay_icon"..i..".png"
                -- iconbg="Icon_BG.png"
                desc = "ac_beerfestival_item_desc_"..i
                id = i
            end
        end
    elseif type=="wqyf" then
        for i=1,2 do
            name = getlocal("ac_wqyf_name_"..key)
            -- pic = "acBeerDay_icon"..key..".png"
            pic="acWqyf_icon_"..key..".png"
            desc = "ac_wqyf_desc_"..key
            id = i
        end
    elseif type=="zjmgc" then
        name = getlocal("activity_zjmgc_tab1_lb6")
        pic="aczjmgc_nl.png"
        desc = getlocal("activity_zjmgc_tab1_lb6")
    elseif type=="anv" then
        local keys={"anv_b1","anv_b2","anv_b3","anv_b4","anv_a1","anv_a2"}
        local names={"acAnni_card1","acAnni_card2","acAnni_card3","acAnni_card4","acAnni_cardBlue","acAnni_cardRed"}
        for i=1,6 do
            if(keys[i]==key)then
                name = getlocal("ac_anniversary2_"..key)
                desc = "ac_anniversary2_"..key
                id = i
                pic=names[i]..".png"
                break
            end
        end
    elseif type=="ad" then
        local keyIdx = RemoveFirstChar(key)
        if key=="r1" then
            name=getlocal("award_1")
            pic="resourse_normal_metal.png"
            desc="resourse_r1_desc"
            iconbg="iconBg_blue.png"
            -- index=1
        elseif key=="r2" then
            name=getlocal("award_2")
            pic="resourse_normal_oil.png"
            desc="resourse_r2_desc"
            iconbg="iconBg_blue.png"
            -- index=2
        elseif key=="r3" then
            name=getlocal("award_3")
            pic="resourse_normal_silicon.png"
            desc="resourse_r3_desc"
            iconbg="iconBg_blue.png"
            -- index=3
        elseif key=="r4" then
            name=getlocal("award_4")
            pic="resourse_normal_uranium.png"
            desc="resourse_r4_desc"
            iconbg="iconBg_blue.png"
            -- index=4
        elseif key=="r6" then
            name = getlocal("allianceDomain_Res_uranium")
            pic="aD_r6_icon.png"
            mpic="aD_r6.png"
            desc="allianceDomain_r6_desc"
            iconbg="iconBg_blue.png"
        elseif key=="r7" then
            name = getlocal("allianceDomain_Res_naturalGas")
            pic="aD_r7_icon.png"
            mpic="aD_r7.png"
            desc="allianceDomain_r7_desc"
            iconbg="iconBg_blue.png"
        elseif key=="g1" then
            name = getlocal("allianceDomain_money")
            pic="aD_money_icon.png"
            mpic="aD_money.png"
            desc="allianceDomain_g1_desc"
            iconbg="iconBg_blue.png"
        elseif key=="r8" then
            name = getlocal("allianceDomain_Res_r8")
            pic="aD_r8_icon.png"
            mpic="aD_r8_icon.png"
            desc="allianceDomain_r8_desc"
            iconbg="iconBg_blue.png"
        end
        -- pic = "fleet_slot_state_gather_9_"..keyIdx..".png"
        -- desc = "ac_docksupervisor_lb5"
        -- id = keyIdx
    elseif type == "atmb" then
        if key=="seacoin" then
            name = getlocal("allianceDomain_money")
            pic="aD_money_icon.png"
            mpic="aD_money.png"
            desc="allianceDomain_g1_desc"
        end
    elseif type=="aj" then -- 异星武器的宝石 对应后端 ajewel
        id = tonumber(RemoveFirstChar(key))
        local ajType = string.sub(key,1,1)
        if ajType=="p" then
            name = getlocal("aw_stone_prop_name_"..id)
            pic = "alien_stone_prop_"..id..".png"
            desc = getlocal("aw_stone_prop_desc_"..id)
            iconbg = "blueBg.png"
            eType = "p"
        elseif ajType=="j" then
            eType = "j"
            name = alienWeaponStoneVoApi:getStoneNameStr(key)
            local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(key)
            pic = stoneCfg.icon
            iconbg = stoneCfg.iconbg
        elseif ajType=="t" then -- 十级宝石
            local stoneVo = alienWeaponStoneVoApi:getStoneVoById(key)
            local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)
            name = alienWeaponStoneVoApi:getStoneNameStr(stoneVo.id)
            pic = stoneCfg.icon
            iconbg = stoneCfg.iconbg
        end
    elseif type=="happyday" then
        local version = acHappydayVoApi:getVersion(  )
        local keys={"happyday_a1","happyday_a2","happyday_a3"}
        local names={"acHappyday_B","acHappyday_D","acHappyday_E"}
        if version > 1 then
            names={"acHappyday_tab2_show1_v","acHappyday_tab2_show2_v","acHappyday_tab2_show3_v"}
        end
        for i=1,#keys do
            if(keys[i]==key)then
                name = getlocal("activity_"..key.."_name")
                desc = "activity_"..key.."_desc"
                id = i
                pic=names[i]..".png"
                iconbg = "blueBg.png"
                if version >1 then
                    name = getlocal("activity_"..key.."_name_v"..version)
                    desc = "activity_"..key.."_desc_v"..version
                    id = i
                    pic=names[i]..version..".png"
                    iconbg = "blueBg.png"
                end
                break
            end
        end
    elseif type=="pl" then --空中打击系统
        local eType=string.sub(key,1,1)
        if eType=="s" then
            name,desc=planeVoApi:getSkillInfoById(key)
            pic,iconbg = planeVoApi:getSkillIconTexture(key)
        end
    elseif type=="dresshat" then
        local keys={"dresshat_a1","dresshat_a2","dresshat_a3","dresshat_a4"}
        local keys_v2={"cjdcj_a1","cjdcj_a2","cjdcj_a3","cjdcj_a4"}
        local names={"acDresshat_icon1","acDresshat_icon2","acDresshat_icon3","acDresshat_point"}
        local names_v2={"acDresshat_icon1_v2","acDresshat_icon2_v2","acDresshat_icon3_v2","acDresshat_point"}
        for i=1,#keys do
            if(keys[i]==key)then
                id = i
                if acDresshatVoApi then
                    local vo=acDresshatVoApi:getAcVo()
                    if vo and vo.appear==1 then
                        name = getlocal("activity_"..key.."_name")
                        desc = "activity_"..key.."_desc"
                        pic=names[i]..".png"
                    else
                        name = getlocal("activity_"..keys_v2[i].."_name")
                        desc = "activity_"..keys_v2[i].."_desc"
                        pic=names_v2[i]..".png"
                    end
                else
                    name=""
                    desc=""
                    pic="Icon_BG.png"
                end
                break
            end
        end
    elseif type=="levelopen" then--百级成就/开启活动 冲级劵和冲级积分
        name= getlocal("activity_baiji_"..key)
        desc= "activity_baiji_"..key.."_desc"
        pic = "acBaiji_item"..string.sub(key,-1)..".png"
    elseif type=="gemwheel" then--钻石轮盘卡
        name= "activity_gemwheel_card_name"
        desc= "activity_gemwheel_card_desc"
    elseif type=="goodsproce" then--物资加工 废弃物
        local keys={"goodsproce_a1","goodsproce_a2","goodsproce_a3","goodsproce_a4"}
        local names={"acGoodsproce_a1","acGoodsproce_a2","acGoodsproce_a3","acGoodsproce_a4"}
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        for i=1,#keys do
            if(keys[i]==key)then
                pic=names[i]..".png"
            end
        end
        iconbg = "Icon_BG.png"
    elseif type=="czzj" then--超装组件
        local keys = {"czzj_a1","czzj_a2","czzj_a3","czzj_a4"}
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        for i=1,#keys do
            if(keys[i]==key)then
                id = i
            end
        end
        pic="acCzzj_chip".. id ..".png"
        iconbg = "acCzzj_chip_bg.png"
    elseif type=="flyskill" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acFlyskill_money.png"
        iconbg = "Icon_BG.png"
    elseif type=="minister" then
        local bgTb={"herominister_heroBkg1.png", "herominister_heroBkg2.png", "herominister_heroBkg3.png", "herominister_heroBkg4.png"}
        local str=string.sub(key, 1, 2)
        local cfg=nil
        if str=="mf" then
            cfg=ministerCfg.mFragmentList[key]
            pic=cfg.icon
            iconbg=bgTb[cfg.quality]
            mpic="minister_sp_small.png"
        elseif str=="sf" then
            cfg=ministerCfg.sFragmentList[key]
            local cfg2=ministerCfg.buffEffectList[cfg.eid]
            pic=cfg2.icon
            iconbg="minister_skill_bkg"..cfg2.attrType..".png"
            mpic="minister_sp_small.png"
        else
            cfg=ministerCfg.propList[key]
            pic = cfg.icon
            iconbg = cfg.iconbg
        end
        name = getlocal(cfg.name)
        desc = cfg.desc
    elseif type=="ten" then -- 超时空补给舰  p=补给品，x=强化材料
        if key=="exp" then
            eType = "exp"
        else
            eType=string.sub(key,1,1)
        end
        if eType=="h" then
            local cfg = tenderVoApi:getPropCfg(key)
            if cfg then
                name = getlocal(cfg.name)
                pic = cfg.icon
                desc = cfg.description
                iconbg = cfg.iconbg
            end
        elseif eType=="x" then
            local cfg = tenderVoApi:getMaterialCfg(key)
            if cfg then
                name = getlocal(cfg.name)
                pic = cfg.icon
                desc = cfg.description
                iconbg = cfg.iconbg
            end
        elseif eType=="exp" then
            name = getlocal("tender_prop_exp_name")
            pic = "tender_exp_icon.png"
            desc = "tender_prop_exp_desc"
            iconbg = "iconBg_blue.png"
        end
    elseif type=="dragonboat" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acDragonboat_money.png"
        iconbg = "Icon_BG.png"
    elseif type=="djjy" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acDjjy_point_icon.png"
        iconbg = "Icon_BG.png"
    elseif type=="fqdzz" then
        if acFqdzzVoApi then
            local vo=acFqdzzVoApi:getAcVo()
            if vo and vo.appear>1 then
                pic="acFqdzz_item_icon"..vo.appear..".png"
                name = getlocal("activity_"..key.."_name"..vo.appear)
                desc = "activity_"..key.."_desc"..vo.appear
                iconbg = "iconBg_green.png"
            else
                name = getlocal("activity_"..key.."_name")
                desc = "activity_"..key.."_desc"
                pic = "acFqdzz_item_icon.png"
                iconbg = "iconBg_green.png"
            end
        else
            name = ""
            desc = ""
            pic = "acFqdzz_item_icon.png"
            iconbg = "iconBg_green.png"
        end
    elseif type=="recruit" then
        pic ="ac_recruit_icon.png"
        iconbg="blueBg.png"
        name=getlocal("ac_recruit_item_name")
        desc="ac_recruit_item_desc"
    elseif type=="gsgc" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acGsgc_"..key..".png"
        iconbg = "Icon_BG.png"
        local version = acGsgcVoApi:getVersion()
        if version>1 then
            name = getlocal("activity_"..key.."_name_v"..version)
            desc = "activity_"..key.."_desc_v"..version
            pic = "acGsgc_"..key.."_v"..version..".png"
        end
    elseif type=="badge" then
        if key == "exp" then--徽章系统经验
            name = getlocal("medal_exp")
            desc = "medal_exp_desc"
            pic = "medal_exp.png"
            iconbg = "iconBg_blue.png"
        else
            eType=string.sub(key,1,2)
            if eType =="mf" then--某徽章碎片
                local medalFragmentCfg = medalVoApi:getMedalFragmentCfgByType(key)
                if medalFragmentCfg then
                    name = medalVoApi:getMedalFragmentName(key)
                    desc = medalVoApi:getMedalFragmentDesc(key)
                    pic = "medal_icon_pos"..medalFragmentCfg.part.."_color"..medalFragmentCfg.quality..".png"
                    iconbg="medal_icon_quality"..medalFragmentCfg.quality..".png"
                end
            elseif eType == "mp" then--徽章系统道具
                name = getlocal("medal_name_"..key)
                desc = "medal_desc_"..key
                pic = "medal_prop_"..key..".png"
                iconbg = "iconBg_blue.png"
            elseif eType == "mw" then--徽章系统道具
                name = "1"
                desc = "1"
                pic = "Icon_BG.png"
                iconbg = "iconBg_blue.png"
            elseif eType == "xp" then
                name = getlocal("medal_name_"..key)
                desc = "medal_desc_"..key
                pic = "medal_prop_"..key..".png"
                iconbg = "iconBg_blue.png"
            elseif eType == "bo" then
                local cfg=badgeCfg.boxList[key]
                name = getlocal(cfg.name)
                desc = cfg.description
                pic = cfg.icon
                iconbg = cfg.iconbg
            elseif eType == "ke" then
                local cfg=badgeCfg.keyList[key]
                name = getlocal(cfg.name)
                desc = cfg.description
                pic = cfg.icon
                iconbg = cfg.iconbg
            end
        end
    elseif type=="zjbjd" then -- 战机补给点
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acZjbjd_"..key..".png"
        iconbg = "Icon_BG.png"
    elseif type=="zjsd" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acZjsd_"..key..".png"
        iconbg = "Icon_BG.png"
    elseif type=="gejpt" then
        local acVo = acGejptVoApi:getAcVo()
        name = getlocal("activity_".. "v".. acVo.appear .. "_" .. key.. "_name")
        desc = "activity_".. "v".. acVo.appear .. "_" .. key.. "_desc"
        pic = "acGejpt_"..key.. "_" .. acVo.appear .. ".png"
        iconbg = "iconBg_blue.png"
    elseif type=="xyjl" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acXyjl_"..key..".png"
        iconbg = "Icon_BG.png"
    elseif type=="stormrocket" then 
        local ixs=string.sub(key,5)
        name = getlocal("ac_stormRocket_map"..ixs)
        desc = "ac_stormRocket_map_desc"..ixs
        pic = "a"..acStormRocketVoApi:getComposeTankID().."_p"..ixs..".png"
    elseif type=="hdlz" then 
        iconbg = "iconBg_blue.png"
        local vo=acHdlzVoApi:getAcVo()
        if vo and vo.appear and vo.appear>1 then
            pic = "ac_hdlz_item_icon_v"..vo.appear..".png"
            name = getlocal("ac_hdlz_item_name_v"..vo.appear)
            desc = "ac_hdlz_item_desc_v"..vo.appear
            if vo.appear == 6 then
                pic = "ac_hdlz_item_icon_v3.png"
            end
        else
            pic = "ac_hdlz_item_icon.png"
            name = getlocal("ac_hdlz_item_name")
            desc = "ac_hdlz_item_desc"
        end
    elseif type=="moscowGamblingGai" then 
        local ixs=string.sub(key,5)
        name = getlocal("ac_moscowGamblingGai_map"..ixs)
        desc = "ac_moscowGamblingGai_map_desc"..ixs
        pic = "BattleParts"..ixs..".png"
        iconbg = "Icon_BG.png"
    elseif type=="republicHui" then 
        local ixs=string.sub(key,2)
        name = getlocal("activity_republicHui_partsName")
        desc = "activity_republicHui_partsDesc"
        pic = "iconPiece_59Tank.png"
    elseif type=="bjbz" then
        name = getlocal("activity_"..key.."_name")
        desc = "activity_"..key.."_desc"
        pic = "acBjbz_"..key..".png"
        iconbg = "Icon_BG.png"
    elseif type=="alienArms" then
        name = getlocal("alienArms_resName_"..key)
        desc = "alienArms_resDesc_"..key
        pic = "alienArms_resIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type=="tac" then
        if key == "exp" then--战术组件经验
            name = getlocal("tactical_exp")
            desc = getlocal("tactical_exp_desc")
            pic = "tactical_expIcon.png"
            iconbg = "iconBg_blue.png"
        elseif key == "point" then--探宝行动点
            name = getlocal("tacLottery_acPoint")
            desc = getlocal("tacLottery_acPoint")
            pic = "tacLottery_acPoint.png"
            iconbg = "iconBg_blue.png"
        else
            eType=string.sub(key,1,1)
            if eType == "r" then
                id = tonumber(RemoveFirstChar(key))
                name = getlocal("tactical_propName_"..key)
                desc = "tactical_propDesc_"..key
                pic = tacticalVoApi:getPropPic(key)
                if key=="r3" then
                    iconbg = "iconBg_blue.png"
                elseif key=="r4" then
                    iconbg = "iconBg_purple.png"
                else
                    iconbg = "iconBg_orange.png"
                end
            elseif eType == "d" then--芯片碎片
                name = tacticalVoApi:getChipFragmentNameById(key)
                desc = "tactical_chipDesc"
                local pic1,pic2 = tacticalVoApi:getChipFragmentPicById(key)
                if pic1 and pic2 then
                    pic = pic2
                    iconbg = pic1
                else
                    pic = "giftBox.png"
                    iconbg = "iconBg_blue.png"
                end
            end
        end
    elseif type=="nhsc" then
        if acNhscVoApi then
            local acVo = acNhscVoApi:getAcVo()
            name = getlocal("activity_v"..acVo.appear.."_" ..key.."_name")
            desc = "activity_v".. acVo.appear.."_"..key.."_desc"
            pic = "acNhsc_"..key..".png"
            iconbg = "Icon_BG.png"
        else
            name = ""
            desc = ""
            pic = "Icon_BG.png"
            iconbg = "Icon_BG.png"
        end
    elseif type=="boatrace" then
        if key=="jetton" then
            name = getlocal("boatRace_jettonName")
            desc = "boatRace_jettonDesc"
            pic = "boatRaceShopIcon.png"
            iconbg = "iconBg_blue.png"
        elseif key=="coin" then
            name = getlocal("boatRace_coinName")
            desc = "boatRace_coinDesc"
            pic = "boatRaceCoinIcon.png"
            iconbg = "blueBg.png"
        end
    elseif type=="boatskin" then
        eType = string.sub(key,1,1)
        if eType=="b" then
            name = getlocal("boatSkin_propName_"..key)
            desc = "boatSkin_propDesc_"..key
            pic = "boatSkin_prop_"..key..".png"
            if key=="b5" then
                iconbg = "iconBg_purple.png"
            else
                iconbg = "iconBg_blue.png"
            end
        elseif eType=="s" then
            local cfg = boatSkinVoApi:getSkinCfg(key)
            name = boatSkinVoApi:getSkinName(key)
            desc = "boatSkin_desc_1"..key
            pic = boatSkinVoApi:getFleetPicWithSkin(4,cfg.shipId,key,true)
        end
    elseif type=="xrqd" then
        name = getlocal("ac_"..key.."_name")
        desc = "ac_"..key.."_desc"
        if key=="xrqd_a1" then
            pic = "acXrqd_item1.png"
        elseif key=="xrqd_a2" then
            pic = "acXrqd_item2.png"
        elseif key=="xrqd_a3" then
            pic = "acXrqd_item3.png"
        elseif key=="xrqd_a4" then
            pic = "acXrqd_item4.png"
        elseif key=="xrqd_a5" then
            pic = "acXrqd_item4.png"
        end
        iconbg = "blueBg.png"
    elseif type=="pjlx" then
        name = getlocal("ac_pjlx_"..key.."_name")
        desc = "ac_pjlx_"..key.."_desc"
        iconbg = "iconBg_blue.png"

        local subItemKey = string.sub(key, 2)
        pic = "acPjlx_item"..subItemKey..".png"

        if key=="a2" then
            iconbg = "iconBg_purple.png"
        end
    elseif type=="peakarena" then
        name = getlocal("peakArena_name_"..key)
        desc = "peakArena_desc_"..key
        pic = "peakArena_icon_"..key..".png"
        iconbg = "blueBg.png"
    elseif type=="jbtb" then
        local appear = 1
        if acJbtbVoApi then
            appear = acJbtbVoApi:getAppear()
        end
        name=getlocal("acjbtb_p_"..key)
        desc=getlocal("acjbtb_pDesc_"..key)
        pic = "acjbtb_p_"..key..".png"
        if key == "double" then
            pic = "acjbtb_p_v"..appear.."_double.png"
        else
            iconbg = "Icon_BG.png"
        end
    elseif type=="overload" then--战机过载
        if key == "exp" then--战机过载经验
            name=getlocal("plane2_exp")
            desc=getlocal("plane2_exp_desc")
            pic= "plane_OL_expCard.png"
            iconbg = "iconBg_blue.png"
        elseif key == "e1" then--零件突破所需道具
            name=getlocal("plane2_e1")
            desc=getlocal("plane2_e1_desc")
            pic= "plane_OL_deviceUpProp.png"
            iconbg = "iconBg_blue.png"
        elseif key == "wexp" then
            name=getlocal("plane2_wexp")
            desc=getlocal("plane2_wexp_desc")
            pic= "plane_OL_device_exp1.png"
            iconbg = "iconBg_blue.png"
        elseif key == "bexp" then
            name=getlocal("plane2_bexp")
            desc=getlocal("plane2_bexp_desc")
            pic= "plane_OL_device_exp2.png"
            iconbg = "iconBg_blue.png"
        else
            eType=string.sub(key,1,1)
            if eType == "c" then--零件
                name=planeOverLoadVoApi:getPartNameById(key)
                desc=getlocal("plane2_partF_desc",{name})
                local bgPic,iconPic = planeOverLoadVoApi:getPartBgAndPic(key)
                pic= iconPic
                iconbg = bgPic
            elseif eType == "f" then--零件碎片
                name=planeOverLoadVoApi:getPartFragmentNameById(key)
                desc=getlocal("plane2_partF_desc",{name})
                local partFragmentCfg = planeOverLoadVoApi:getPartFragmentCfgById(key)
                if partFragmentCfg then
                    local bgPic,iconPic = planeOverLoadVoApi:getPartBgAndPic(partFragmentCfg.component)
                    pic= iconPic
                    iconbg = bgPic
                end
            elseif eType == "g" then--过载装置
                local deviceCfgId=Split(key,"_")[1]
                local deviceCfg = planeOverLoadVoApi:getDeviceCfgById(deviceCfgId)
                desc=""
                if deviceCfg then
                    local color = planeOverLoadVoApi:getDeviceColorById(deviceCfgId)
                    local attType = string.sub(deviceCfgId,1,-2)
                    name=getlocal("plane2_deviceName_quality"..color)..getlocal("plane2_deviceName_"..attType)
                    pic= "plane_OL_device_"..attType..".png"
                    iconbg = "plane_OL_device_iconBg"..deviceCfg.type.."_"..color..".png"
                end
            end
        end
    elseif type=="wardirect" then
        eType = string.sub(key,1,1)
        if eType=="b" or eType=="c" or eType=="r" then
            name = getlocal("warDirect_prop_name_"..key)
            desc = "warDirect_prop_desc_"..key
            pic = "warDirect_propIcon_"..key..".png"
            iconbg = "iconBg_blue.png"
        elseif eType=="f" then
            id = tonumber(string.sub(key,2))
            name = warDirectorVoApi:getSkillFragmentName(key)
            desc = warDirectorVoApi:getSkillFragmentDesc(key)
            pic = warDirectorVoApi:getSkillPicName("j"..id)
            iconbg = "iconBg_purple.png"
        end
    elseif type=="uniondrill" then
        eType = string.sub(key,1,1)
        if key=="score" then
            name = getlocal("unionDrill_score")
            desc = "unionDrill_scoreDesc"
            pic = "unionDrill_coin.png"
            iconbg = "blueBg.png"
        elseif key=="s1" then
            name = getlocal("unionDrill_s1")
            desc = "unionDrill_s1Desc"
            pic = "unionDrill_coin2.png"
            iconbg = "blueBg.png"
        end
    elseif type=="tzjw" then
        -- id = tonumber(string.sub(key,string.len(key)))
        id = tonumber(string.sub(key,string.len("tzjw_p") + 1))
        name = getlocal("ac_tzjw_prop"..id)
        desc = "ac_tzjw_prop"..id.."_desc"
        pic = "ac_tzjw_p"..id..".png"
        if id ==11 then
            pic = "ac_tzjw_p8.png"
        elseif id == 12 then
            pic = "ac_tzjw_p9.png"
        elseif id == 13 then
            pic = "ac_tzjw_p10.png"
        end
        iconbg = "blueBg.png"
    elseif type=="adj" then -- 将领副官
        name,desc,pic,iconbg = heroAdjutantVoApi:getAdjPropInfo(key)
        eType = string.sub(key,1,1)
    elseif type=="uniadj" then -- 副官万能碎片
        name,desc,pic,iconbg = heroAdjutantVoApi:getAdjPropInfo(key)
        eType = string.sub(key,1,1)
    elseif type=="tzdh" then
        local vo=acTzdhVoApi:getAcVo()
        name=getlocal("ac_tzdh_p2_name")
        desc=getlocal("ac_tzdh_p2_desc")
        pic="ac_tzdh_p2.png"
        if vo and vo.version and vo.version>1 then
            name=getlocal("ac_tzdh_p"..(vo.version+1).."_name")
            desc=getlocal("ac_tzdh_p"..(vo.version+1).."_desc")
            pic="ac_tzdh_p"..(vo.version+1)..".png"
        end
        iconbg = "blueBg.png"
        eType = string.sub(key,6)
    elseif type=="fgtx" then
        pic ="ac_fgtx_zs.png"
        -- iconbg="blueBg.png"
        name=getlocal("ac_fgtx_item_name")
        desc="ac_fgtx_item_desc"
    elseif type=="fgtx_v2" then
        pic ="ac_fgtx_zs_v2.png"
        name=getlocal("ac_fgtx_item_name_v2")
        desc="ac_fgtx_item_desc_v2"
    elseif type=="ycy" then
        pic = "ac_ycy_icon_"..key..".png"
        iconbg = "iconBg_blue.png"
        name = getlocal("acYcy_propName_"..key)
        desc = "acYcy_propDesc_"..key
    elseif type=="wxtm" then -- 五星同盟活动相关道具（五周年活动）
        pic = "acWxtm_icon_"..key..".png"
        iconbg = "blueBg.png"
        name = getlocal("acWxtm_propName_"..key)
        desc = "acWxtm_propDesc_"..key
    elseif type == "coin" then
        pic = "acGpsj_icon_"..key..".png"
        iconbg = "blueBg.png"
        name = getlocal("acGpsj_propName_"..key)
        desc = "acGpsj_propDesc_"..key
    elseif type=="jtkcd" then
        local vo=acJtkcdVoApi:getAcVo()
        pic = "ac_jtkcd_item.png"
        iconbg = "blueBg.png"
        name = getlocal("acJtkcd_propName")
        desc = getlocal("acJtkcd_propDesc",{vo.acCfg.descParm[2], vo.acCfg.descParm[1]})
    elseif type=="plat" then
        name = getlocal("platWar_"..key.."_name")
        desc = "platWar_"..key.."_desc"
        pic = "platWar_icon_"..key..".png"
        iconbg = "blueBg.png"
    elseif type=="elite" then -- 精英战舰
        local cfg = eliteShipVoApi:getPropCfg(key)
        name = getlocal(cfg.name)
        desc = cfg.desc
        pic = cfg.icon
        iconbg = cfg.iconbg
        index = cfg.index
        eType = cfg.type
        id = tonumber(RemoveFirstChar(key))
    elseif type == "aum" then
        eType = string.sub(key,1,1)
        id = tonumber(RemoveFirstChar(key))
        name = getlocal("armyUniform_name_"..key)
        if eType == "p" then
            local cfg = armyUniformVoApi:getPropCfg(key)
            desc = "armyUniform_desc_"..key
            pic = "armyUniform_icon_"..key..".png"
            iconbg = cfg.iconbg
            index = cfg.index
        elseif eType == "u" then
            local cfg = armyUniformVoApi:getUniformCfg(key)
            name = getlocal("armyUniform_name_"..cfg.name)
            pic = "aum_icon_"..cfg.suitType.."_"..cfg.position..".png"
            iconbg = "aum_equipBg1"..cfg.quality..".png"
        end
    elseif type == "lshg" then
        eType = string.sub(key,1,1)
        id = tonumber(RemoveFirstChar(key))
        name = getlocal("ac_lshg_propName_"..key)
        desc = "ac_lshg_propDesc_"..key
        pic = "ac_lshg_prop_"..key..".png"
        if key == "p4" then
            iconbg = "orangeBg.png"
        else
            iconbg = "blueBg.png"
        end
    elseif type=="xwtb" then -- 旋涡探宝活动道具
        name = getlocal("ac_xwtb_item_name_"..key)
        desc = "ac_xwtb_item_desc_"..key
        if key == "p1" then
            pic = "ac_xwtb_cardBg3.png"
        else
            pic = "acXwtb_icon_"..key..".png"
            iconbg = "blueBg.png"
        end
    elseif type=="znjy" then -- 周年集运活动道具
        name = getlocal("ac_znjy_item_name_"..key)
        desc = "ac_znjy_item_desc_"..key
        pic = "acZnjy_icon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type=="gxhy" then -- 周年集运活动道具
        name = getlocal("ac_gxhy_item_name_"..key)
        desc = "ac_gxhy_item_desc_"..key
        pic = "acGxhy_icon_"..key..".png"
        iconbg = "blueBg.png"
    elseif type=="jntt" then -- 金牛踏蹄积分 ac_jntt_v6_item_name_p1
        local vo = acJnttVoApi:getAcVo()
        name = getlocal("ac_jntt_item_name_"..key)
        desc = "ac_jntt_item_desc_"..key
        pic = "acJntt_icon_"..key..".png"
        if vo and vo.version == 6 then 
            name = getlocal("ac_jntt_v6_item_name_p1")
            desc = getlocal("ac_jntt_v6_item_desc_p1")
            pic = "ac_jntt_v6_box.png"
        elseif vo and vo.version == 7 then
            name = getlocal("ac_jntt_v7_item_name_p1")
            desc = getlocal("ac_jntt_v7_item_desc_p1")
            pic = "ac_jntt_v7_box.png"
        elseif vo and (vo.version == 8 or vo.version == 9) then
            name = getlocal("ac_jntt_v8_item_name_p1")
            desc = getlocal("ac_jntt_v8_item_desc_p1")
            pic = "ac_jntt_v8_box1_icon.png"
            if vo and vo.buyed and vo.buyed == true then
                name = getlocal("ac_jntt_v8_item_name_p2")
                desc = getlocal("ac_jntt_v8_item_desc_p2")
                pic = "ac_jntt_v8_box2_icon.png"
            end
        elseif vo and (vo.version == 12 or vo.version == 13) then
            name = getlocal("ac_jntt_v10_item_name_p1")
            desc = getlocal("ac_jntt_v10_item_desc_p1")
            pic = "ac_jntt_v8_box1_icon.png"
            if vo and vo.buyed and vo.buyed == true then
                name = getlocal("ac_jntt_v10_item_name_p2")
                desc = getlocal("ac_jntt_v10_item_desc_p2")
                pic = "ac_jntt_v8_box2_icon.png"
            end
        elseif vo and (vo.version == 14 or vo.version == 15) then
            name = getlocal("ac_jntt_v11_item_name_p1")
            desc = getlocal("ac_jntt_v11_item_desc_p1")
            pic = "ac_jntt_v8_box1_icon.png"
            if vo and vo.buyed and vo.buyed == true then
                name = getlocal("ac_jntt_v11_item_name_p2")
                desc = getlocal("ac_jntt_v11_item_desc_p2")
                pic = "ac_jntt_v8_box2_icon.png"
            end
        elseif vo and (vo.version == 16 or vo.version == 17) then
            name = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_name_p1")
            desc = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_desc_p1")
            pic = "ac_jntt_v8_box1_icon.png"
            if vo and vo.buyed and vo.buyed == true then
                name = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_name_p2")
                desc = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_desc_p2")
                pic = "ac_jntt_v8_box2_icon.png"
            end
        elseif vo and vo.acCfg and vo.acCfg.version >= 13 then
            name = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_name_p1")
            desc = getlocal("ac_jntt_v13_item_desc_p1", {getlocal("activity_jntt_title_v"..vo.acCfg.version)})
            pic = "ac_jntt_v"..vo.acCfg.version.."_box1_icon.png"
            if vo and vo.buyed and vo.buyed == true then
                name = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_name_p2")
                desc = getlocal("ac_jntt_v13_item_desc_p2", {getlocal("activity_jntt_title_v"..vo.acCfg.version)})
                pic = "ac_jntt_v"..vo.acCfg.version.."_box2_icon.png"
            end
        end
        iconbg = "iconBg_blue.png"
    elseif type == "xsnd" then
        if string.find(key,"props_p") ~=nil then
            id=tonumber(string.sub(key,string.len("props_p")+1))
        end
        if id then
            local pid="p"..id
            local prop=propCfg[pid]
            if prop then
                name=getlocal(prop.name)
                desc=prop.description
                pic=prop.icon
                iconbg=prop.iconbg
            end
        end
    elseif type=="bjwz" then -- 补给物资道具
        name = getlocal("ac_bjwz_item_name_"..key)
        desc = "ac_bjwz_item_desc_"..key
        pic = "ac_bjwz_reward21.png"
        iconbg = "blueBg.png"
    elseif type=="nsx" then -- 女神像道具
        local vo=acNsxVoApi:getAcVo()
        name = getlocal("ac_nsx_item_name_"..key)
        desc = "ac_nsx_item_desc_"..key
        pic = "acNsx_icon_"..key..".png"
        if vo and vo.appear >= 2 then
			name = getlocal("ac_nsx_c"..vo.appear.."_item_name_"..key)
            desc = "ac_nsx_c"..vo.appear.."_item_desc_"..key
            pic = "acNsx_icon_c"..vo.appear.."_"..key..".png"
		end
        --iconbg = "blueBg.png"
    elseif type=="tbdzz" then -- 探宝大作战v3道具
        name = getlocal("ac_tbdzz_item_name_"..key)
        desc = "ac_tbdzz_item_desc_"..key
        pic = "acTbdzz_icon_"..key..".png"
        iconbg = "blueBg.png"
    elseif type=="jscs2" then -- jscs2道具
        name = getlocal("ac_jscs2_item_name_"..key)
        desc = "ac_jscs2_item_desc_"..key
        pic = "acJscs2_icon_"..key..".png"
        --iconbg = "blueBg.png"
    elseif type=="wyjz" then -- 五一集字道具
        name = getlocal("ac_wyjz_item_name_"..key)
        desc = "ac_wyjz_item_desc_"..key
        pic = "acWyjz_icon_"..key..".png"
        --iconbg = "blueBg.png"
    elseif type=="zsbbx" then -- 钻石百宝箱 增加返利比和存储上限的展示
        name = getlocal("ac_zsbbx_item_name_"..key)
        desc = "ac_zsbbx_item_desc_"..key
        pic = "acZsbbx_icon_"..key..".png"
        --iconbg = "blueBg.png"
    elseif type=="leg" then -- 每日特惠礼包 展示军团宝箱
        name = "testteset"
        desc = "testteset"
        pic = allianceGiftVoApi:getGiftBoxIcon(1)
        iconbg = "alliancegift_boxBg.png"
    elseif type=="allianceGift" then -- 展示军团宝箱 通用
        local gid = tonumber(RemoveFirstChar(key))
        name = getlocal("alliance_gift_name_"..gid)
        desc = "testteset"
        pic = allianceGiftVoApi:getGiftBoxIcon(gid)
        iconbg = "alliancegift_boxBg.png"
    elseif type=="merge" then -- 合成工厂
        name = getlocal("hcgc_item_name_"..key)
        desc = getlocal("hcgc_item_desc_"..key)
        pic = "hcgc_icon_"..key..".png"
    elseif type=="mergeUnlock" then -- 合成工厂
        name = getlocal("hcgc_unlock_name")
        desc = getlocal("hcgc_unlock_desc")
        pic = "hcgc_unlock_icon.png"
        -- iconbg = "blueBg.png"
    elseif type=="zqjl" then
        name = getlocal("zqjl_item_name_"..key)
        desc = getlocal("zqjl_item_desc_"..key)
        pic = "zqjl_icon_"..key..".png"
        -- pic = "blueBg.png"
    elseif type=="lucky" then -- 赠送福袋 福袋
        name = getlocal("activity_zsfd_daoju")
        desc = getlocal("activity_zsfd_miaoshu")
        pic = "acZsfd_fudai_icon.png"
        local vo=activityVoApi:getActivityVo("zsfd")
        if vo and vo.version == 2 then
            name = getlocal("activity_zsfd_daoju_v2")
            desc = getlocal("activity_zsfd_miaoshu_v2")
            pic = "acZsfd_fudai_icon_2.png"
        elseif vo and vo.version == 3 then
            name = getlocal("activity_zsfd_daoju_v3")
            desc = getlocal("activity_zsfd_miaoshu_v3")
            pic = "acZsfd_fudai_icon_3.png" 
        elseif vo and vo.version == 4 then
            name = getlocal("activity_zsfd_daoju_v4")
            desc = getlocal("activity_zsfd_miaoshu_v4")
            pic = "acZsfd_fudai_icon_4.png" 
        end
        iconbg = "iconBg_blue.png"
    elseif type=="adjdraw" then -- 副官轮盘 子弹券
        name = getlocal("activity_fglp_props")
        desc = getlocal("activity_fglp_props_des")
        pic = "ac_fglp_ticket_icon.png"
        iconbg = "blueBg.png"
    elseif type=="rcxl" then -- 日常训练3道具
        name = getlocal("ac_rcxl3_item_name_"..key)
        desc = "ac_rcxl3_item_desc_"..key
        pic = "acRcxl3_icon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type=="yjxd" then -- --营救行动
        name = getlocal("ac_yjxd_"..key.."_name")
        desc = "ac_yjxd_"..key.."_desc"
        if key=="p1" then
            pic = "acYjxd_item1.png"
        elseif key=="p2" then
            pic = "acYjxd_item2.png"
        elseif key=="p3" then
            pic = "acYjxd_item3.png"
        elseif key=="p4" then
            pic = "acYjxd_item4.png"
        elseif key=="p5" then
            pic = "acYjxd_item5.png"
        end
        iconbg = "iconBg_blue.png"
    elseif type=="hygd" then
        name = getlocal("ac_hygd_item_name_"..key)
        desc = "ac_hygd_item_desc_"..key
        iconbg = "iconBg_blue.png"
        if key=="p1" then
            pic = "ac_hygd_item1.png"
        elseif key=="p2" then
            pic = "ac_hygd_item2.png"
        end
    elseif type=="xsdh" then 
        name = getlocal("ac_xsdh_"..key.."_name")
        desc = "ac_xsdh_"..key.."_desc"
        if key=="p1" then
            pic = "acXsdh_item1.png"
        end
        iconbg = "iconBg_blue.png"
    elseif type=="yfqh" then 
        name = getlocal("ac_yfqh_"..key.."_name")
        desc = "ac_yfqh_"..key.."_desc"
        if key=="p1" then
            pic = "ac_yfqh_item_p1.png"
        else
            pic = "ac_yfqh_item_" .. key .. ".png"
        end
        iconbg = "iconBg_blue.png"
    elseif type=="double112019" then 
        name = getlocal("ac_d11_"..key.."_name")
        desc = "ac_d11_"..key.."_desc"
        pic = "ac_double112021_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type=="flzk" then  -- 福利折扣
        name = getlocal("ac_flzk_"..key.."_name")
        desc = "ac_flzk_"..key.."_desc"
        pic = "ac_flzk_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type=="airs" then -- 战争飞艇
        local aType = string.sub(key,1,1)
        local bType = string.sub(key,1,2)
        if aType=="p" then
            name = getlocal("airship_prop_"..key.."_name")
            pic = "airship_prop_"..key..".png"
            desc = getlocal("airship_prop_"..key.."_desc")
            local quality=airshipCfg.propList[key].quality
            iconbg = G_iconBkg_new_tb[quality]
            eType = "p"
        elseif aType=="a" then
            name = getlocal("warAirShip_airShip_name_"..key)
            pic = "airship_prop_"..key..".png"
            desc = ""
            iconbg = G_iconBkg_new_tb[1]
            eType = "a"
        elseif aType=="f" then
            local quality=airshipCfg.fragmentList[key].quality
            name = getlocal("warAirShip_sp_name_"..key)
            pic = "warAirShip_icon_"..key..".png"
            desc = getlocal("warAirShip_sp_desc_"..key)
            iconbg = G_iconBkg_new_tb[quality]
            -- mpic="newUI_suiPian.png"
            eType = "f"
        elseif aType=="s" then
            if bType=="sf" then
                local id=string.sub(key,3)
                name,desc=warAirShipVoApi:getSkillDesc(key)
                pic = "warAirShip_hx_icon_s"..id..".png"
                local quality=airshipCfg.sfragmentList[key].quality
                iconbg = G_iconBkg_new_tb[quality]
                mpic="newUI_suiPian.png"
                eType = "sf"
            else
                name,desc=warAirShipVoApi:getSkillDesc(key)
                pic = "warAirShip_hx_icon_"..key..".png"
                local quality=airshipCfg.skill[key].quality
                iconbg = G_iconBkg_new_tb[quality]
                eType = "s"
            end
        end
    elseif type == "dlft" then -- 点亮飞艇活动道具
        name = getlocal("ac_dlft_"..key.."_name")
        desc = getlocal("ac_dlft_"..key.."_desc", {acDlftVoApi and acDlftVoApi:getAcCfg("tipsValue1")})
        pic = "ac_dlft_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "formation" then
        local quality=armyFormationVoApi:getConfig("propList")[key].quality
        name = getlocal("armyFormation_itemName_"..key)
        pic = "armyFormation_itemIcon_"..key..".png"
        desc = getlocal("armyFormation_itemDesc_"..key)
        iconbg = G_iconBkg_new_tb[quality]
    elseif type == "tdHook" then -- 塔防挂机随机奖励展示 纯前端用
        local quality=3
        name = getlocal("towerDefence_lbHook_boxName_"..key)
        pic = "towerDefence_lbHook_boxIcon_"..key..".png"
        desc = getlocal("towerDefence_lbHook_boxDesc_"..key)
        iconbg = G_iconBkg_new_tb[quality]
    elseif type == "fd" then -- 2022年愚人节活动道具
        name = getlocal("acYrj2022_itemName_"..key)
        desc = getlocal("acYrj2022_itemDesc_"..key)
        pic = "ac_yrj2022_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "tenderTech" then -- 补给舰科技
        name = getlocal("ac_tendertech_"..key.."_name")
        desc = "ac_tendertech_"..key.."_desc"
        pic = "tenderTech_prop_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "fhj" then -- 复活节探宝活动道具
        name = getlocal("ac_fhjtb_"..key.."_name")
        desc = "ac_fhjtb_"..key.."_desc"
        pic = "ac_fhjtb_itemIcon_"..key..".png"
        local vo=activityVoApi:getActivityVo("fhjtb")
        if vo and vo.appear == 4 and key == "p3" then
            pic = "ac_fhjtb_itemIcon_"..key.."_v4.png"
        end

        iconbg = "iconBg_blue.png"
    elseif type == "zlcb" then
        if string.find(key,"props_p") ~=nil then
            id=tonumber(string.sub(key,string.len("props_p")+1))
        end
        if id then
            local pid="p"..id
            local prop=propCfg[pid]
            if prop then
                name=getlocal(prop.name)
                desc=prop.description
                pic=prop.icon
                iconbg=prop.iconbg
            end
        end
    elseif type == "ftlb" then
        name = getlocal("ac_ftlb_"..key.."_name")
        desc = "ac_ftlb_"..key.."_desc"
        pic = "ac_ftlb_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "dinner" then -- 军团宴会
        name = getlocal("ac_aDinner_"..key.."_name")
        desc = "ac_aDinner_"..key.."_desc"
        pic = "ac_aDinner_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "allianceDinner" then
        local realKey = Split(key, "_")[2]
        name = getlocal("ac_aDinner_"..realKey.."_name")
        desc = "ac_aDinner_"..realKey.."_desc"
        pic = "ac_aDinner_itemIcon_"..realKey..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "fqzz" then
        name = getlocal("ac_fqzz_"..key.."_name")
        desc = "ac_fqzz_"..key.."_desc"
        pic = "ac_fqzz_"..key..".png"
        local quality = 1
        require("luascript/script/game/gamemodel/activity/acFqzzVoApi")
        local cfg = acFqzzVoApi:getCfg()
        for k,v in pairs(cfg.picList) do
            if v.name == "fqzz_"..key then
                quality = v.iconbg
            end
        end
        iconbg = G_iconBkg_new_tb[quality]
    elseif type == "lzjs" then
        name = getlocal("ac_lzjs_"..key.."_name")
        desc = "ac_lzjs_"..key.."_desc"
        pic = "ac_lzjs_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "cszx" then
        name = getlocal("ac_cszx_"..key.."_name")
        desc = "ac_cszx_"..key.."_desc"
        pic = "ac_cszx_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "nzcx" then -- 年中促销 积分道具
        name = getlocal("ac_nzcx_propName_"..key)
        desc = "ac_nzcx_propDesc_"..key
        pic = "ac_nzcx_propIcon.png"
        iconbg = "iconBg_blue.png"
    elseif type == "qcbs" then
        name = getlocal("ac_qcbs_"..key.."_name")
        desc = "ac_qcbs_"..key.."_desc"
        pic = "ac_qcbs_prop_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "lldj" then
        local cfg=acLldjVoApi:getCfg().itemValueTb
        iconbg = "iconBg_blue.png"

        local vo = acLldjVoApi:getVo()

        -- 天梯科技的属性加成
        local attAddRate = 0
        if vo and vo.st then
            attAddRate = warTechVoApi:getAddNumByDes(18, vo.st)
        end        

        if key=="b1" or key=="b2" or key=="b3" or key=="b4" or key=="b5" or key=="b6" or key=="b100" then
            name=getlocal("lldj_item_b1_name", {cfg[key][1]})
            desc=getlocal("lldj_item_b1_desc", {cfg[key][2]*(1+attAddRate)*100})
            pic = "acLldj_buff_icon1.png"
        elseif key=="b7" or key=="b8" or key=="b9" or key=="b10" or key=="b11" or key=="b12" or key=="b200" then
            name=getlocal("lldj_item_b7_name", {cfg[key][1]})
            desc=getlocal("lldj_item_b7_desc", {cfg[key][2]*(1+attAddRate)*100})
            pic = "acLldj_buff_icon2.png"
        elseif key=="p1" or key=="p2" or key=="p3" or key=="p4" or key=="p5" or key=="p6" then
            local fg=G_isGermony()==true and cfg[key].gem or cfg[key].cn
            if G_checkPlatIsUs() == true then
                fg = cfg[key].na
            end
            local gem1=G_getMoneyName(fg[1])
            local gem2=gem1-G_getMoneyName(fg[2])
            name=getlocal("lldj_item_p1_name", {gem1, gem2})
            desc=getlocal("lldj_item_p1_desc", {gem1, gem2})
            pic = "acLldj_item_icon_p1.png"
            iconbg = "iconBg_orange.png"
        elseif key=="j1" then
            name=getlocal("lldj_item_j1_name")
            desc=getlocal("lldj_item_j1_desc")
            pic = "acLldj_task_icon.png"
        end
    elseif type == "jszlg" then -- 军事展览馆
        name = getlocal("ac_jszlg_"..key.."_name")
        desc = "ac_jszlg_"..key.."_desc"
        pic = "ac_jszlg_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
        if key == "p99" or key == "p99" then
            iconbg = "iconBg_orange.png"
        elseif key == "p1" then
            iconbg = "iconBg_green.png"
        end
    elseif type == "kjjh" then
        name = getlocal("ac_kjjh_"..key.."_name")
        desc = "ac_kjjh_"..key.."_desc"
        pic = "ac_kjjh_icon_"..key..".png"
        if key == "k2" or key == "k3" or key == "k4" or key == "k5" then
            pic = "tendTechSpeedUp.png"
        end
        iconbg = "iconBg_blue.png"
    elseif type == "command" or type == "comd" then
        name = getlocal("commandProp_"..key.."_name")
        desc = "commandProp_"..key.."_desc"
        pic = "commandProp_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "zhp" then -- 杂货铺
        name = getlocal("ac_zhp_"..key.."_name")
        desc = "ac_zhp_"..key.."_desc"
        pic = "ac_zhp_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "dbzb" then
        local vo = acDbzbVoApi:getAcVo()
        local verStr = ""
        if vo and vo.appear and vo.appear > 1 then
            verStr = "_v"..vo.appear
        end
        name = getlocal("ac_dbzb_"..key.."_name")
        desc = "ac_dbzb_"..key.."_desc"
        pic = "ac_dbzb_"..key..".png"
        iconbg = "iconBg_blue.png"
        if key == "p5" then
            pic = "ac_dbzb_"..key..verStr..".png"
        end
    elseif type == "hhjs" then -- 年中促销 积分道具
        eType = string.sub(key,1,1)
        if eType=="a" then
            pic = "acHhjs_prop_"..key..".png"
            name = getlocal("acHhjs_name_"..key)
            desc = "acHhjs_desc_"..key
            iconbg = "iconBg_blue.png"
        elseif eType=="r" then
            pic = "acHhjs_box_"..key..".png"
            name = " "
            desc = "null"
        end
    elseif type == "zzft" then -- 组装飞艇
        name = getlocal("ac_zzft_"..key.."_name")
        desc = "ac_zzft_"..key.."_desc"
        pic = "ac_zzft_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "dmt" then -- 军旅宿舍
        local quality = 2
        local colorList = {"gray","green","blue","purple","orange","red"}
        if string.sub(key,1,1) == "f" then
            local cfg = dormitoryVoApi:getFurnCfgById(dormitoryVoApi:getFragCfgById(key).targetID)
            local cfg1 = dormitoryVoApi:getFragCfgById(key)
            quality = cfg.quality
            iconbg = "iconBg_"..colorList[quality]..".png"
            name = getlocal("dormitory_frag_name",{getlocal("dormitory_"..cfg1.targetID.."_name")})
            desc = "dormitory_frag_desc"
            descParam = {cfg1.need,getlocal("dormitory_"..cfg1.targetID.."_name")}
            pic = cfg.iconId
        else
            if string.sub(key,1,1) == "d" then
                local cfg = dormitoryVoApi:getFurnCfgById(key)
                quality = cfg.quality
                iconbg = "iconBg_"..colorList[quality]..".png"
                name = getlocal("dormitory_"..key.."_name")
                desc = "dormitory_"..key.."_desc"
                pic = cfg.iconId
            elseif string.sub(key,1,1) == "b" then
                id = tonumber(RemoveFirstChar(key))
                name = getlocal("dormitory_"..key.."_name")
                desc = "dormitory_"..key.."_desc"
                iconbg = "iconBg_blue.png"
                if id >= 100 then
                    pic = "dormitory_propIcon_"..key..".png"
                else
                    iconbg = "iconBg_"..colorList[id+1]..".png"
                    pic = "dmt_box_b"..id..".png"
                end
            else
                local num = tonumber(RemoveFirstChar(key))
                if num > 100 and num < 200 then
                    quality = num%10
                    iconbg = "iconBg_"..colorList[quality+1]..".png"
                    name = getlocal("dormitory_"..key.."_name")
                    desc = "dormitory_"..key.."_desc"
                    pic = "dormitory_cl"..quality..".png"
                else
                    if num == 1 then
                        quality = 1
                    end
                    if num == 23 then
                        quality = 6
                    end
                    iconbg = "iconBg_"..colorList[quality]..".png"
                    name = getlocal("dormitory_"..key.."_name")
                    desc = "dormitory_"..key.."_desc"
                    pic = "dormitory_"..key..".png"
                    if num >= 995 and num <= 997 then
                        pic = "dormitory_p998.png"
                    end
                end
            end
        end
    elseif type == "sjbzl" then -- 世界杯战令
        name = getlocal("ac_sjbzl_"..key.."_name")
        desc = "ac_sjbzl_"..key.."_desc"
        pic = "ac_sjbzl_itemIcon_"..key..".png"
        if key == "a1" then
            pic = "propIcon_p6340.png"
        end
        iconbg = "iconBg_blue.png"
    elseif type == "lhdk" then -- 联合对抗
        name = getlocal("ac_lhdk_"..key.."_name")
        desc = "ac_lhdk_"..key.."_desc"
        pic = "ac_lhdk_itemIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "jjsjs" then -- 家具设计师
        name = getlocal("ac_jjsjs_"..key.."_name")
        desc = "ac_jjsjs_"..key.."_desc"
        pic = "ac_jjsjs_"..key..".png"
        iconbg = "iconBg_blue.png"
    elseif type == "me" then
        local isSpecial = false
        pic =  "warTale_prop_"..key..".png" 
        iconbg = "iconBg_blue.png"
        if key == "scost" then
            iconbg = "iconBg_purple.png"
        end
        local nameKey =  "warTale_name_" .. key
        name = getlocal(nameKey)
        desc = "warTale_desc_" .. key
        eType = string.sub(key, 1, 1)
        if eType == "c" then
            name = warTaleVoApi:getCardName(key)
            desc = "warTale_cardDesc"
        end
        if eType == "c" then
            pic, iconbg = warTaleVoApi:getItemPicAndBg(key)
        elseif eType == "z" then
            pic, iconbg = warTaleVoApi:getDrawCardIcon(key)
        end
    elseif type == "elslpd" and key == "p2" then
        require("luascript/script/game/gamemodel/activity/acElslpdVoApi")
        local vo = acElslpdVoApi:getAcVo()
        local cfg = acElslpdVoApi:getCfg()
        if vo.choose and vo.choose ~= 0 then
            local chooseItem = FormatItem(cfg.choiceList[vo.choose].r1)[1]
            name = chooseItem.name
            desc = chooseItem.desc
            pic = chooseItem.pic
        else
            name = getlocal("alienMines_unkown")
            desc = "ac_elslpd_chooseFirst"
            pic = "ac_elslpd_wenhao.png"
        end
        iconbg = "iconBg_blue.png"
    elseif type == "uniformTech" then
        name = getlocal("commonPropName_"..type.."_"..key)
        desc = "commonPropDesc_"..type.."_"..key
        pic = "commonPropIcon_"..type.."_"..key..".png"
        if key == "p1" then
            iconbg = "iconBg_orange.png"
        elseif key == "p2" then
            iconbg = "iconBg_blue.png"
        end
    elseif type == "seaDrill" then -- 军团演习
        if string.sub(key,1,1) == "p" then
            name = getlocal("commonPropName_"..type.."_"..key)
            desc = "commonPropDesc_"..type.."_"..key
            pic = "commonPropIcon_"..type.."_"..key..".png"
            iconbg = "iconBg_blue.png"
        elseif string.sub(key,1,1) == "b" then
            name = getlocal("commonPropName_"..type.."_"..key)
            desc = "commonPropDesc_"..type.."_"..key
            local buff = seaDrillWarVoApi:getCfg("propList")[key]
            local value = buff.buffValue
            if buff.rBuff == "b3" then
                value = buff.buffValue*100
            end
            pic = "seaDrillWar_buff"..string.sub(buff.rBuff,2).."_"..value..".png"
            if key == "b1" or key == "b4" then
                iconbg = "iconBg_red.png"
            elseif key == "b2" or key == "b5" then
                iconbg = "iconBg_orange.png"
            elseif key == "b3" or key == "b6" then
                iconbg = "iconBg_purple.png"
            elseif key == "b7" then
                iconbg = "iconBg_blue.png"
            end
        end
    elseif type == "hylb" then -- 信息雷达集结礼包
        id = tonumber(RemoveFirstChar(key))
        name = getlocal("alliance_gift_name2_"..id)
        desc = "alliance_gift_desc2"..id
        pic = "allianceGift_infoStation"..id..".png"
        -- iconbg = G_iconBkg_new_tb[id]
    elseif type == "mecha" then -- 灭世机甲
        local headStr = string.sub(key, 1, 2)
        -- 机甲碎片  材料道具  粉末
        if headStr == "mf" or headStr == "mp" or headStr == "cf" or headStr == "pr" then 
            eType = headStr
        else
            headStr = string.sub(key, 1, 1)
            if headStr == "i" or headStr == "e" or headStr == "c" or headStr == "g" then -- 控制室仪器经验  机甲经验  核心芯片
                eType = headStr
            end
        end
        if eType == "c" then
            local cfg = mechaVoApi:getCardCfg(key)
            name = mechaVoApi:getCardName(key)
            desc = getlocal("mecha_card_propDesc"..cfg.quality)
            pic = mechaVoApi:getCpuPic(cfg.core)
            iconbg = mechaVoApi:getCardBgPic(key)
            index = 0 - (cfg.quality * 10000 + (tonumber(string.sub(key, 2)) or 0))
        elseif eType == "pr" then
            local showInfo = mechaVoApi:getPrShowInfo(key)
            name = showInfo.name
            desc = showInfo.desc
            pic = showInfo.icon
            if showInfo.quality == 4 then
                iconbg = "iconBg_orange.png"
            elseif showInfo.quality == 3 then
                iconbg = "iconBg_purple.png"
            end
        elseif key == "e5" or key == "g1" then -- 领地玩法的两种道具
            local pCfg = mechaGameVoApi:getPropCfg(key)
            if pCfg then
                iconbg = G_iconBkg_new_tb[pCfg.quality]
            end
            name = getlocal("mecha_propName_"..key)
            desc = "mecha_propDesc_"..key
            pic = "mecha_icon_"..key..".png"
            index = pCfg.index
        else
            local cfg = mechaVoApi:getCfg("propList")[key]
            name = getlocal("mecha_propName_"..key)
            desc = "mecha_propDesc_"..key
            pic = "mecha_icon_"..key..".png"
            iconbg = "iconBg_blue.png"
            if cfg then
                index = cfg.index
                iconbg = G_iconBkg_new_tb[cfg.quality]
            end
        end
    elseif type == "mechaGame" then -- 领地玩法的buff和船的假道具
        local eType = string.sub(key,1,1)
        iconbg = "iconBg_gray.png"
        if key == "ship" then -- 船
            name = getlocal("mechaGame_shipName")
            desc = "mechaGame_shipDesc"
            pic = "mechaGame_fleet0.png"
        elseif eType == "b" then -- buff
            name = getlocal("mechaGame_bName_"..key)
            desc = "mechaGame_bDesc_"..key
            pic = "mechaGame_buffIcon_"..key..".png"
        end
    elseif type == "warTech" then -- 天梯科技
        local cfg = warTechVoApi:getPropCfg(key)
        name = getlocal("warTech_propName_"..key)
        desc = "warTech_propDesc_"..key
        pic = "warTech_pIcon_"..key..".png"
        iconbg = "iconBg_blue.png"
        if cfg then
            index = cfg.index
            iconbg = G_iconBkg_new_tb[cfg.quality]
        end
    elseif type=="cwzj" then --船坞专精
        name = getlocal("ac_cwzj_cost_item_name")
        desc = "ac_cwzj_cost_item_desc"
        pic = "ac_cwzj_itemIcon.png"
        iconbg = "iconBg_purple.png"
    elseif type=="jjsw" then
        name = getlocal("ac_jjsw_item_a1_name")
        desc = "ac_jjsw_item_a1_desc"
        pic = "ac_jjsw_item_icon.png"
        iconbg = "iconBg_blue.png"
    elseif type == "jlby" then
        pic = "ac_jlby_icon_"..key..".png"
        name = getlocal("ac_jlby_name_"..key)
        desc = "ac_jlby_desc_"..key
        if key=="a8" then
            iconbg = "iconBg_orange.png"
        else
            iconbg = "iconBg_blue.png"
        end
        if acJlbyVoApi then
            local cfg = acJlbyVoApi:getCfg()
            local qTb = cfg.qua[tonumber(RemoveFirstChar(key))]
            if qTb then
                iconbg = G_iconBkg_new_tb[qTb.quality]
            end
        end
    elseif type=="hwsr" then
        name = getlocal("ac_hwsr_name_a1")
        desc = "ac_hwsr_desc_a1"
        pic = "ac_hwsr_a1_icon.png"
        iconbg = "iconBg_blue.png"
    elseif type=="fdqgz" then
        name = getlocal("acFdqGz_item_name")
        desc = "acFdqGz_item_desc"
        pic = "acFdqgz_icon_jq.png"
        iconbg = "iconBg_blue.png"
    elseif type=="xpggl" then
        name = getlocal("ac_xpggl_name_a1")
        desc = "ac_xpggl_desc_a1"
        pic = "ac_xpggl_a1_icon.png"
        iconbg = "iconBg_blue.png"
    elseif type=="xpyfs" then
        name = getlocal("ac_xpyfs_name_a1")
        desc = "ac_xpyfs_desc_a1"
        pic = "acXpyfs_item.png"
        iconbg = "iconBg_blue.png"
    elseif type=="yxrhl" then
        name = getlocal("ac_yxrhl_name_"..key)
        desc = "ac_yxrhl_desc_"..key
        pic = "acYhrhl_icon"..RemoveFirstChar(key)..".png"
        iconbg = "iconBg_blue.png"
    elseif type=="lbdb" then
        name = getlocal("ac_lbdb_p1_name")
        desc = "ac_lbdb_p1_desc"
        pic = "ac_lbdb_p1.png"
    elseif type=="hwlk" then
       if key=="p1" then
            name=getlocal("ac_hwlk_p1_name")
            pic="acHwlkP1.png"
            desc="ac_hwlk_p1_desc"
            iconbg="iconBg_blue.png"
        elseif key=="p2" then
            name=getlocal("ac_hwlk_p2_name")
            pic="acHwlkP2.png"
            desc="ac_hwlk_p2_desc"
            iconbg="iconBg_blue.png"
        end
    elseif type=="fknd" then
        if key=="p1" then
            name = getlocal("acFknd_p1_name")
            desc = "acFknd_p1_desc"
            pic = "acFknd_gold.png"
        elseif key=="p2" then
            name=getlocal("acFknd_p2_name")
            pic="acFknd_bl"..num..".png"
            desc="acFknd_p2_desc"
            -- iconbg="iconBg_blue.png"
        end
    elseif type=="fmhd" then
        pic = "acLogging_"..key..".png"
        name = getlocal("acLogging_name_"..key)
        desc = "acLogging_desc_"..key
    elseif type=="mmmy" then
        pic = "acMmmy_item_"..key..".png"
        name = getlocal("acMmmy_name_"..key)
        desc = "acMmmy_desc_"..key
    elseif type=="seawars" then
        pic = "ac_hhzf_item_"..key..".png"
        name = getlocal("ac_hhzf_item_name_"..key)
        desc = "ac_hhzf_item_desc_"..key
        iconbg="iconBg_blue.png"
    else
        name,pic,desc,id,index,eType,equipId,iconbg,mpic,descParam = G_getItem2(type,key,num)
    end
    -- mPic:小尺寸图标
    return name,pic,desc,id,index,eType,equipId,iconbg,mpic,descParam
end

-- item 格式整理之后的奖励对象  size 图片的大小，如100  isShowInfo 是否显示详细信息面板（true or false）layerNum 图标要放置的面板的layerNum, callback回调 
--是否在图片的右下角显示奖励个数
function G_getItemIcon(item,size,isShowInfo,layerNum,callback,container,addDesc,isHuoxianmingjianggai,callbackParm,isshowNum,iconBgSize,numFontSize,isHideInfoPanelNum,numFormat,isNoBg,isHideHasNum,param)
    if item then
        local iconSize=100
        if size then
            iconSize=size
        end
        local function showInfoHandler(hd,fn,idx)
            -- print("~~~~~~~~~~~~~showInfoHandler~~~~~~~~~~",container:getIsScrolled())
            --注意：如果container是当前图标icon所在tv,那么下面这句判断无效，因为container==nil,此时可以通过callback方法来判断是否可以点击
            --当然如果这里的container不是当前icon所在tv,还是有效的
            if container and container:getIsScrolled()==true then
                do return end
            end

            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local isShow=true
            if callback then
                if callbackParm then
                    isShow = callback(callbackParm)
                else
                    isShow = callback()
                end

                if isShow==nil then
                    isShow=true
                end
            end
            if isShowInfo and layerNum and isShow==true then
                PlayEffect(audioCfg.mouseClick)
                require "luascript/script/componet/propInfoDialog"
                if item.type=="e" then
                    if item.eType=="a" or item.eType=="f" then
                        local isAccOrFrag=true
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,isAccOrFrag)
                    else
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                    end
                elseif item.type=="aj" and item.eType=="j" then
                    local stoneVo = G_clone(alienWeaponStoneVoApi:getStoneCfgById(item.key))
                    stoneVo.id=item.key
                    if stoneVo then
                        stoneVo.isHideSkill=true
                        alienWeaponStoneVoApi:showStoneInfoSmallDialog(layerNum+1,-1,stoneVo)
                    end
                elseif item.type=="se" or item.type=="se2" then
                    require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                    local smallDialog=superEquipInfoDialog:new()
                    smallDialog:init(layerNum+1,item.key,4)
                elseif item.type and item.type=="am" then
                    if item.key=="exp" then
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,hideNum)
                    else
                        armorMatrixVoApi:showInfoSmallDialog(nil,layerNum+1,false,item.key,1)
                    end
                elseif item.type and item.type == "badge" and item.eType == "mf" then
                    medalVoApi:showMedalFragmentInfoDialog(item,layerNum+1)
                elseif item.type=="lucky" then -- 赠送福袋 福袋
                    acZsfdVoApi:showluckyBagReward()
                elseif item.type=="pl" then
                    local eType=string.sub(item.key,1,1)
                    if eType=="s" then
                        planeVoApi:showInfoSmallDialog(item.key,layerNum+1,false)
                    end
                elseif item.type=="aum" then
                    local eType=string.sub(item.key,1,1)
                    if eType=="u" then
                        armyUniformVoApi:showUniformPropInfoDialog(layerNum+1, item)
                    else
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                    end

                elseif item.type=="h" then
                    if item.eType=="j" then --将领副官
                        heroAdjutantVoApi:showInfoSmallDialog(layerNum + 1, {item.key})
                    elseif item.eType=="h" then
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
                        local td = acHuoxianmingjiangHeroInfoDialog:new("h"..item.id, item.starNum)
                        local dialog = td:init("PanelHeaderPopup.png",layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
                        sceneGame:addChild(dialog, layerNum + 1)
                    elseif item.eType=="s" then
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                    end
                elseif item.type=="adj" then --将领副官相关
                    -- local subType = string.sub(item.key,1,1)
                    -- if subType == "p" then
                    --     propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                    -- else
                        heroAdjutantVoApi:showInfoSmallDialog(layerNum + 1, {item.key})
                    -- end
                elseif item.type=="uniadj" then -- 万能碎片
                    local subType = string.sub(item.key,1,1)
                    if subType == "p" then
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                    end
                elseif item.type and item.type == "overload" and item.key ~= "exp" and item.key ~= "e1" and item.key ~= "wexp" and item.key ~= "bexp" then
                    local olType=string.sub(item.key,1,1)
                    if olType == "c" then--零件
                        planeOverLoadVoApi:showPartInfoSDialog2(item.key,item.num,layerNum+1)
                    elseif olType == "f" then--零件碎片
                        planeOverLoadVoApi:showPartFInfoSDialog2(item.key,item.num,layerNum+1)
                    elseif olType == "g" then--过载装置
                        planeOverLoadVoApi:showDevicePageSDialog2(item.key,item.num,layerNum+1)
                    end
                elseif item.type == "p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].useGetBaseskin and base.baseSkinSwitch2 == 1 then
                    baseSkinVoApi:showSkinPropInfoDialog(item,layerNum+1)
                elseif item.type == "p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].useGetBasewall and base.baseWallSwitch == 1 then
                    baseSkinVoApi:showSkinPropInfoDialog(item,layerNum+1,nil,"Wall")
                elseif item.type == "p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].useGetImage and base.armyUniformSwitch == 1 then
                    require "luascript/script/game/gamemodel/activity/acXzzzVoApi"
                    local iid = propCfg["p"..item.id].useGetImage.iid
                    acXzzzVoApi:showImageSD(layerNum+1, iid)
                elseif item.type == "ten" and item.eType == "h" and tonumber(RemoveFirstChar(item.key)) > 200 then -- 指定的补给品
                    if base.tenderSwitch==1 then
                        local tenderPropCfg = tenderVoApi:getPropCfg(item.key)
                        local propInfo = {}
                        propInfo[1] = item.key
                        propInfo[2] = tenderVoApi:bin2Dec(tenderPropCfg.attContain)
                        propInfo[3] = tenderPropCfg.skill
                        tenderVoApi:showPropInfoSmallDialog(layerNum+1,nil,nil,true,propInfo)
                    end
                elseif item.type == "p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].useGetBoatSkin and propCfg["p"..item.id].useGetBoatSkin.id and base.boatSkinSwitch == 1 then
                    boatSkinVoApi:showPropDisplaySmallDialog(layerNum+1,item)
                elseif item.type=="wardirect" then
                    warDirectorVoApi:showSkillPropInfoSmallDialog(layerNum+1,item)
                elseif item.type=="leg" then
                    require "luascript/script/game/gamemodel/activity/acMrthlbVoApi"
                    acMrthlbVoApi:showallianceBox(layerNum+1)
                elseif item.type=="allianceGift" then
                    require "luascript/script/game/gamemodel/allianceGift/allianceGiftVoApi"
                    local boxLv = 0
                    if param and param.boxLv then
                        boxLv = param.boxLv
                    end
                    allianceGiftVoApi:showBoxRp(layerNum+1,boxLv,string.sub(item.key,2))
                elseif item.type=="zqjl" and item.key~="p9999" then
                    acZqjlVoApi:showCellInfoPanel(layerNum+1, item.key)
                elseif item.type=="dmt" and string.sub(item.key,1,1) == "d" then--
                    dormitoryVoApi:showFurnDetail(layerNum+1,CCSizeMake(560,420),nil,item.key,1,nil,nil)
                elseif item.type == "tr" and acLhljBoxVoApi and acLhljBoxVoApi:getTroopsCfgById(item.key) then
                    local troopConfig = acLhljBoxVoApi:getTroopsCfgById(item.key)
                    if troopConfig.tType == 8 then
                        acLhljBoxVoApi:showTroopInfoSD(layerNum+1, {tid=item.key})
                    else
                        local params = {
                            data = acLhljBoxVoApi:getShipDetailData(item.key),
                            pos = 1,
                            isShip = true,
                        }
                        acLhljBoxVoApi:showEquipDetailSD(layerNum+1,params)
                    end
                elseif item.name then
                    if item.key == "energy" then
                        propInfoDialog:create(sceneGame,item,layerNum+1,nil, true,nil,addDesc)
                    elseif item.type == "aw" then
                        propInfoDialog:create(sceneGame,item,layerNum+1,true,nil,addDesc)
                    else
                        if isHuoxianmingjianggai==true then
                            propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,nil,nil,true)                            
                        else
                            if(isHideInfoPanelNum)then
                                propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,true)
                            elseif(isHideHasNum)then
                                propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,true)
                            else
                                propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                            end
                        end
                    end
                end
            end
        end
        local icon
        if item.type=="t" then 
            local bgname = "greenBg.png"                  --糖果
            for i=1,4 do
                if item.key =="t1" then
                    local pic ="sweet_1.png"
                    bgname="greenBg.png"
                elseif item.key =="t2" then
                    local pic ="sweet_2.png"
                    bgname="blueBg.png"
                elseif item.key =="t3" then
                    local pic ="sweet_3.png"
                    bgname="purpleBg.png"
                elseif item.key =="t4" then
                    local pic ="sweet_4.png"
                    bgname="orangeBg.png"
                end
                icon = GetBgIcon(item.pic,showInfoHandler,bgname)
            end
        elseif item.type=="adj" then --将领副官相关
            -- local subType = string.sub(item.key,1,1)
            -- if subType == "p" then -- 万能碎片
            --     icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
            -- else
                icon = heroAdjutantVoApi:getAdjutantIcon(item.key, nil, nil, showInfoHandler)
            -- end
        elseif item.type=="uniadj" then -- 副官万能碎片
            local subType = string.sub(item.key,1,1)
            if subType == "p" then -- 万能碎片
                icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
            end
        elseif item.type=="h" then
            if item.eType=="h" then
                local productOrder=item.num
                icon = heroVoApi:getHeroIcon(item.key,productOrder,true,showInfoHandler)
                item.starNum=tonumber(productOrder)
                item.num=1
            elseif item.eType=="e" then
                icon = GetBgIcon(item.pic,showInfoHandler, item.iconbg)
            elseif item.eType=="j" then --将领副官
                icon=heroAdjutantVoApi:getAdjutantIcon(item.key,nil,nil,showInfoHandler)
            else
                icon = heroVoApi:getHeroIcon(item.key,1,false,showInfoHandler)
            end
        elseif item.type and item.type=="e" then
            if item.eType then
                if item.eType=="a" then
                    icon = accessoryVoApi:getAccessoryIcon(item.key,iconSize/100*80,iconSize,showInfoHandler)
                elseif item.eType=="f" then
                    icon = accessoryVoApi:getFragmentIcon(item.key,iconSize/100*80,iconSize,showInfoHandler)
                elseif item.pic and item.pic~="" then
                    icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
                end
            end
        elseif item.equipId then
            local eType=string.sub(item.equipId,1,1)
            if eType=="a" then
                icon = accessoryVoApi:getAccessoryIcon(item.equipId,iconSize/100*80,iconSize,showInfoHandler)
            elseif eType=="f" then
                icon = accessoryVoApi:getFragmentIcon(item.equipId,iconSize/100*80,iconSize,showInfoHandler)
            elseif eType=="p" then
                icon = LuaCCSprite:createWithSpriteFrameName(accessoryCfg.propCfg[award.equipId].icon,showInfoHandler)
            end
        elseif item.type=="aj" and item.eType~="p" then -- 异星宝石
            local stoneVo = alienWeaponStoneVoApi:getStoneVoById(item.key)
            if stoneVo then
                icon = alienWeaponStoneVoApi:getStoneIcon(showInfoHandler,stoneVo,true,nil,true)
            end
            if icon==nil then
                icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
            end
        elseif item.type == "p" and item.id ~= nil and tonumber(item.id) >= 701 and tonumber(item.id) <= 790 then--石箱
            if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
            end
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
            icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
        elseif item.type == "p" and item.id ~= nil and tonumber(item.id) >= 2130 and tonumber(item.id) <= 2164 then--铭牌
            if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
            end
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
            icon = GetBgIcon(item.pic,showInfoHandler,nil,size-10)
        elseif item.type == "p" and item.id ~= nil and tonumber(item.id) >= 6576 and tonumber(item.id) <= 6615 then--魂石箱
            if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
            end
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
            icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
        elseif item.type and item.type=="am" then
            if item.key=="exp" then
                icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
            else
                icon=armorMatrixVoApi:getArmorMatrixIcon(item.key,100,100,showInfoHandler,1)
            end
        elseif item.type and item.type=="pl" then --空中打击系统相关
            local eType=string.sub(item.key,1,1)
            if eType=="s" then --技能
                icon=planeVoApi:getSkillIcon(item.key,iconSize,showInfoHandler,item.num)
            end
        elseif item.type and item.type == "badge" then
            local afType=string.sub(item.key,1,2)
            if afType == "mf" then
                icon = medalVoApi:getMedalFragmentIcon(item.key,false,showInfoHandler)
            elseif afType == "mw" then
                icon = medalVoApi:getMedalCfgIcon(item.key,showInfoHandler)
            elseif item.pic and item.pic~="" then
                icon = LuaCCSprite:createWithSpriteFrameName(item.pic,showInfoHandler)
            end
        elseif item.type and item.type == "overload" and item.key ~= "exp" and item.key ~= "e1" and item.key ~= "wexp" and item.key ~= "bexp" then
            local olType=string.sub(item.key,1,1)
            if olType == "c" then--零件
                icon = planeOverLoadVoApi:getPartIcon(item.key,nil,nil,showInfoHandler)
            elseif olType == "f" then--零件碎片
                icon = planeOverLoadVoApi:getPartFragmentIcon(item.key,nil,showInfoHandler)
            elseif olType == "g" then--过载装置
                local cfgId=Split(item.key,"_")[1]
                local rank=tonumber(Split(item.key,"_")[2])
                icon = planeOverLoadVoApi:getDeviceIcon(cfgId,rank,nil,showInfoHandler)
            end
        elseif item.type == "me" and item.eType == "c" then
            icon = warTaleVoApi:getCardIcon(item.key, showInfoHandler,false)
        elseif item.type == "mecha" and item.eType == "c" then
            icon = mechaVoApi:getCardSp(nil, callback, layerNum, nil, showInfoHandler, item.key)
        elseif item.type == "tr" then
            icon = acLhljBoxVoApi:getTroopsIcon(item.key, showInfoHandler)
        elseif item.pic and item.pic~="" then
            if item.key == "energy" then
                icon = GetBgIcon(item.pic,showInfoHandler)
            elseif item.type == "mm" and item.pic ~= "iconPiece_59Tank.png" then--图标自带底框的就不再进来
                icon = GetBgIcon(item.pic,showInfoHandler,nil,iconSize - 35)
            else
                local iconPicName = item.pic
                if item.type=="ad" and isNoBg==1 and item.mPic then
                    iconPicName = item.mPic
                end
                icon = LuaCCSprite:createWithSpriteFrameName(iconPicName,showInfoHandler)
            end
        end
        if icon then
            local posX = 0
            local posY = 0
            -- if item.type=="p" and item.id~=nil and (item.id>=446 and item.id<=450) then
            --     iconSize = iconSize - 10
            --     posX = 5
            --     posY = 5
            -- end
            local scale=math.min(iconSize/icon:getContentSize().width,iconSize/icon:getContentSize().height) 
            if item.type=="aum" then -- 军装的缩放需要特殊处理
                local eType=string.sub(item.key,1,1)
                if eType=="u" then
                    local cfg = armyUniformVoApi:getUniformCfg(item.key)
                    if cfg and cfg.position and cfg.position ~= 7 then
                        scale = math.min((iconSize + 80)/icon:getContentSize().width,iconSize/icon:getContentSize().height) 
                    end
                end

            end
            icon:setScale(scale)
            
            if item.type and item.type=="f" then
                if equipCfg and equipCfg.quality then
                    item.iconbg = "equipBg_green.png"
                    if equipCfg.quality[1] and item.num and item.num<equipCfg.quality[1] then
                        item.iconbg="equipBg_green.png"
                    elseif equipCfg.quality[2] and item.num and item.num<equipCfg.quality[2] then
                        item.iconbg="equipBg_blue.png"
                    elseif equipCfg.quality[3] and item.num and item.num<equipCfg.quality[3] then
                        item.iconbg="equipBg_purple.png"
                    elseif equipCfg.quality[3] and item.num and item.num>=equipCfg.quality[3] then
                        item.iconbg="equipBg_orange.png"
                    end
                end
            end

            local iconBg = nil
            -- 判断图标是否需要背景
            if(isNoBg and isNoBg==1)then
            elseif item.iconbg and item.iconbg~="" then
                iconBg = CCSprite:createWithSpriteFrameName(item.iconbg)
                local bgsize = iconBgSize==nil and iconSize or iconBgSize
                iconBg:setScale((bgsize/iconBg:getContentSize().width)/scale)
                iconBg:setPosition(getCenterPoint(icon))
                iconBg:setTag(1501)
                icon:addChild(iconBg,-1)
            end

            if iconBgSize and iconBgSize > iconSize and iconBg == nil then
                local scale=math.min(iconBgSize/icon:getContentSize().width,iconBgSize/icon:getContentSize().height) 
                icon:setScale(scale)
            end

            if isshowNum == true then
                local fontSize = G_t11
                if numFontSize~=nil then
                    fontSize = numFontSize
                end
                local numStr = item.num
                if numFormat==true then
                    numStr = FormatNumber(numStr)
                end
                local numLabel=GetTTFLabelWrap("x"..numStr,fontSize,CCSizeMake(90,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
                numLabel:setAnchorPoint(ccp(1,0))
                numLabel:setPosition(icon:getContentSize().width-10-posX,-posY)
                icon:addChild(numLabel,1)
                numLabel:setScale(1/scale)
            end

            if item.type and item.type=="p" and item.id then
                local pid="p"..item.id
                local prop=propCfg[pid]

                if prop.iconsg ~= nil then
                    local addSp = CCSprite:createWithSpriteFrameName(prop.iconsg)
                    if addSp then
                        addSp:setAnchorPoint(ccp(0.5,0.5))
                        addSp:setPosition(getCenterPoint(icon))
                        icon:addChild(addSp)
                    end
                end

                if(prop.composeGetProp~=nil or prop.fragment==1) and (prop.iconSign1 == nil)then
                    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                    fragmentSp:setAnchorPoint(ccp(0,1))
                    fragmentSp:setPosition(ccp(5,icon:getContentSize().height-5))
                    icon:addChild(fragmentSp)
                end

                if prop.useGetRebate then
                    local mPrice,gold,mType = G_getPriceBySection(prop.useGetRebate[1])
                    local priceStr =getlocal("buyGemsPrice2",{mType,mPrice})
                    if G_isKakao()==true then
                        priceStr = getlocal("buyGemsPrice2",{mPrice,mType})
                    end
                    local buyGemsPrice=GetTTFLabel(priceStr,G_t11)
                    buyGemsPrice:setAnchorPoint(ccp(1,1))
                    buyGemsPrice:setPosition(ccp(icon:getContentSize().width-10,icon:getContentSize().height-5))
                    icon:addChild(buyGemsPrice)
                end

                if prop.iconSign1 then -- 加速道具左上角时间的标记
                    local picStr = prop.iconSign1
                    G_addSp(icon, ccp(0, G_getH(icon)), picStr, {anchorCcp=ccp(0,1), childNum=1})
                end

                if prop.iconSign2 then -- 右上角标记
                    local picStr = prop.iconSign2
                    G_addSp(icon, ccp(G_getW(icon), G_getH(icon)), picStr, {tag = 66,anchorCcp=ccp(1,1), childNum=1})
                end

                if prop.iconSign3 then -- 左下角标记
                    local picStr = prop.iconSign3
                    G_addSp(icon, ccp(0, 0), picStr, {anchorCcp=ccp(0,0), childNum=1})
                end

                if prop.et then
                    local lbEt = G_addLb(icon, ccp(G_getW(icon)-5, G_getH(icon)-15), prop.et, 18, {anchorCcp=ccp(1,0.5)})
                    G_addSp(icon,ccp(G_getPx(lbEt)-G_getW(lbEt)-5, G_getPy(lbEt)),"entropy_expIcon.png",{anchorCcp = ccp(1, 0.5), scale=0.3})
                end

                -- 资源道具图标需要手动加个数量的展示（使用后只获得一种资源的资源道具会有picNums这个字段，表示的是会获得这种资源的数量）
                if prop and prop.picNums and prop.useGetResource then
                    local numLb = G_addLb(icon, ccp(G_getW(icon)/2, G_getH(icon) - 19), FormatNumber(prop.picNums), 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(210, 183, 141)})
                elseif prop and prop.picNums and prop.uesGetLimit then
                    G_addLb(icon, ccp(G_getW(icon)/2, G_getH(icon) - 12), FormatNumber(prop.picNums), 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=ccc3(210, 183, 141)})
                end

                if prop and prop.addNum and prop.addNum>0 then
                    local addNumPic = "addnum_"..prop.addNum..".png"
                    local addNumBgPic = ""
                    if item.iconbg=="iconBg_green.png" then
                        addNumBgPic="addnum_green.png"
                    elseif item.iconbg=="iconBg_blue.png" then
                        addNumBgPic="addnum_blue.png"
                    elseif item.iconbg=="iconBg_purple.png" then
                        addNumBgPic="addnum_purple.png"
                    elseif item.iconbg=="iconBg_orange.png" then
                        addNumBgPic="addnum_orange.png"
                    end                    
                    print("----dmj----addNumPic:"..addNumPic.."---addNumBgPic:"..addNumBgPic.."---prop.addNum:"..prop.addNum)
                    local addNumBgSp=CCSprite:createWithSpriteFrameName(addNumBgPic)
                    addNumBgSp:setPosition(ccp(addNumBgSp:getContentSize().width/2+5,iconSize-addNumBgSp:getContentSize().height/2-8))
                    icon:addChild(addNumBgSp)
                    local addNumSp=CCSprite:createWithSpriteFrameName(addNumPic)
                    addNumSp:setPosition(getCenterPoint(addNumBgSp))
                    addNumBgSp:addChild(addNumSp)
                end
            elseif item.type and item.type == "kjjh" then
                local itemCfg = acBjkjjhVoApi:getAcPropCfg(item.key)
                if itemCfg then
                    local timePic = "tendTechTime_"..item.key..".png"
                    G_addSp(icon, ccp(0, G_getH(icon)), timePic, {anchorCcp=ccp(0,1), childNum=1})
                end
            elseif item.type and item.type=="aw" and item.key ~= "exp" and item.key ~= "y1" then
                local afType=string.sub(item.key,1,2)
                if afType=="af" then
                    local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                    fragmentSp:setAnchorPoint(ccp(0,1))
                    fragmentSp:setPosition(ccp(10,icon:getContentSize().height-10))
                    icon:addChild(fragmentSp)
                end
            elseif item.type and item.type=="tac" and item.eType == "d" then
                local fragmentSp = CCSprite:createWithSpriteFrameName("alienWeapon_fragmentIcon.png")
                fragmentSp:setAnchorPoint(ccp(0,1))
                fragmentSp:setPosition(ccp(10,icon:getContentSize().height-10))
                icon:addChild(fragmentSp)
            elseif item.type and item.type=="at" then
                aiTroopsVoApi:checkIcon(icon, item.key)
            elseif item.type and item.type=="minister" then
                if icon and item.key then
                    local subKey=string.sub(item.key,1,2)
                    local iconW=G_getW(icon)
                    local iconH=G_getH(icon)
                    if subKey=="mf" or subKey=="sf" then
                        G_addSp(icon, ccp(iconW-20, iconH-20), "minister_sp_small.png" , {scale=1, anchorCcp=ccp(0.5,0.5)})
                    end
                end
            elseif item.type and item.mPic and (item.type=="bjx" or item.type=="airs" or item.type=="drt") then
                local iconW=G_getW(icon)
                local iconH=G_getH(icon)
                G_addSp(icon, ccp(iconW-20, iconH-20), item.mPic , {scale=1, anchorCcp=ccp(0.5,0.5)})
            elseif item.type=="aum" then -- 军装道具需要添加套装标识
                local eType=string.sub(item.key,1,1)
                if eType=="u" and iconBg then
                    local cfg = armyUniformVoApi:getUniformCfg(item.key)
                    local suitIconSp = armyUniformVoApi:getSuitIcon(cfg.suitType)
                    suitIconSp:setAnchorPoint(ccp(0, 1))
                    suitIconSp:setPosition(3, iconBg:getContentSize().height-3)
                    suitIconSp:setScale((45 / suitIconSp:getContentSize().width)/iconBg:getScale())
                    iconBg:addChild(suitIconSp,2)
                end
            elseif item.type=="dmt" then
                local eType=string.sub(item.key,1,1)
                if eType == "p" then
                    local num = tonumber(RemoveFirstChar(item.key))
                    if num > 100 and num < 200 then
                        local room = (num-100-num%10)/10
                        G_addSp(icon,ccp(G_getW(icon)-31,45),"dormitory_num"..room.."01.png",{anchorCcp=ccp(0.5,0.5)})
                    end
                    if num >= 995 and num <= 998 then
                        if num == 995 then
                            G_addSp(icon,ccp(15,G_getH(icon)-15),"dormitory_shipType1.png",{anchorCcp=ccp(0.5,0.5)})
                        end
                        if num == 996 then
                            G_addSp(icon,ccp(15,G_getH(icon)-15),"dormitory_shipType2.png",{anchorCcp=ccp(0.5,0.5)})
                        end
                        if num == 997 then
                            G_addSp(icon,ccp(15,G_getH(icon)-15),"dormitory_shipType4.png",{anchorCcp=ccp(0.5,0.5)})
                        end
                        if num == 998 then
                            G_addSp(icon,ccp(15,G_getH(icon)-15),"dormitory_shipType8.png",{anchorCcp=ccp(0.5,0.5)})
                        end
                    end
                elseif eType == "f" then
                    G_addSp(icon,ccp(15,G_getH(icon)-15),"sign1_prop_fragment.png",{anchorCcp=ccp(0.5,0.5)})
                    require "luascript/script/config/gameconfig/dormitoryCfg"
                    local targetCfg = dormitoryCfg.furniture[dormitoryCfg.fragmentList[item.key].targetID]
                    if targetCfg.shipType then
                        G_addSp(icon,ccp(15,15),"dormitory_shipType"..targetCfg.shipType..".png",{anchorCcp=ccp(0.5,0.5)})
                    end
                end
            elseif item.type == "mecha" then
                local headStr = string.sub(item.key, 1, 2)
                if headStr == "cf" then
                elseif headStr == "pr" then
                    local iconW=G_getW(icon)
                    local iconH=G_getH(icon)
                    local prCfg = mechaVoApi:getPrCfg(item.key)
                    -- 左上角位置
                    G_addSp(icon, ccp(15, iconH-15), "mechaCR_pos"..prCfg.pos..".png", {scale=1, anchorCcp=ccp(0.5,0.5)})
                    -- 右上角核心
                    if prCfg.expType then
                        G_addSp(icon, ccp(iconW-15, iconH-15), "mechaCR_flag"..prCfg.expType..".png", {scale=1, anchorCcp=ccp(0.5,0.5)})
                    end
                else
                    local eType = string.sub(item.key, 1, 1)
                    if eType == "c" and iconBg then
                        local bgSp = G_addSp(iconBg, getCenterPoint(iconBg), "mecha_cardCellBg.png", {noTouch=true, childNum=-1, anchorCcp=ccp(0.5,0.5)})
                        bgSp:setScale((G_getW(iconBg)+5)/G_getW(bgSp))
                    end
                end
            elseif item.type == "mechaGame" then
                local eType = string.sub(item.key,1,1)
                if eType == "b" then
                    if iconBg then
                        iconBg:setVisible(false)
                    end
                    local color = mechaGameVoApi:getBuffBgColor(item.key, item.num)
                    local bgStr = G_iconBkg_new_tb[color]
                    G_addSp(icon, getCenterPoint(icon), bgStr, {noTouch=true, childNum=-1, anchorCcp=ccp(0.5,0.5)})
                end
            elseif item.type and item.type=="relic" and item.eType == "f" then
                G_addSp(icon, ccp(0,icon:getContentSize().height), "relic_fragment.png", {noTouch=true, childNum=1, anchorCcp=ccp(0,1)})
            end
            return icon,scale,iconBg
        end
        return nil
    end
    return nil
end

--奖励信息展示
function G_showItemInfo(item,layerNum,addDesc,isHuoxianmingjianggai,isHideInfoPanelNum)
    require "luascript/script/componet/propInfoDialog"
    if item.type=="e" then
        if item.eType=="a" or item.eType=="f" then
            local isAccOrFrag=true
            propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,isAccOrFrag)
        else
            propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
        end
    elseif item.type=="aj" and item.eType=="j" then
        local stoneVo = G_clone(alienWeaponStoneVoApi:getStoneCfgById(item.key))
        stoneVo.id=item.key
        if stoneVo then
            stoneVo.isHideSkill=true
            alienWeaponStoneVoApi:showStoneInfoSmallDialog(layerNum+1,-1,stoneVo)
        end
    elseif item.type=="se" or item.type=="se2" then
        require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
        local smallDialog=superEquipInfoDialog:new()
        smallDialog:init(layerNum+1,item.key,4)
    elseif item.type and item.type=="am" then
        if item.key=="exp" then
            propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,hideNum)
        else
            armorMatrixVoApi:showInfoSmallDialog(nil,layerNum+1,false,item.key,1)
        end
    elseif item.type and item.type == "badge" and item.eType == "mf" then
        medalVoApi:showMedalFragmentInfoDialog(item,layerNum+1)
    elseif item.type=="pl" then
        local eType=string.sub(item.key,1,1)
        if eType=="s" then
            planeVoApi:showInfoSmallDialog(item.key,layerNum+1,false)
        end
    elseif item.type=="h" then
        if item.eType=="j" then --将领副官
            heroAdjutantVoApi:showInfoSmallDialog(layerNum + 1, {item.key})
        elseif item.eType=="h" then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
            local td = acHuoxianmingjiangHeroInfoDialog:new("h"..item.id, item.starNum)
            local dialog = td:init("PanelHeaderPopup.png",layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
            sceneGame:addChild(dialog, layerNum + 1)
        end
    elseif item.type=="adj" then --将领副官相关
        -- local subType = string.sub(item.key,1,1)
        -- if subType == "p" then
        --     propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
        -- else
            heroAdjutantVoApi:showInfoSmallDialog(layerNum + 1, {item.key})
        -- end
    elseif type=="uniadj" then -- 副官万能碎片
        local subType = string.sub(item.key,1,1)
        if subType == "p" then
            propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
        end
    elseif item.type and item.type == "overload" and item.key ~= "exp" and item.key ~= "e1" and item.key ~= "wexp" and item.key ~= "bexp" then
        local olType=string.sub(item.key,1,1)
        if olType == "c" then--零件
            planeOverLoadVoApi:showPartInfoSDialog2(item.key,item.num,layerNum+1)
        elseif olType == "f" then--零件碎片
            planeOverLoadVoApi:showPartFInfoSDialog2(item.key,item.num,layerNum+1)
        elseif olType == "g" then--过载装置
            planeOverLoadVoApi:showDevicePageSDialog2(item.key,item.num,layerNum+1)
        end
    elseif item.type == "p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].useGetBaseskin and base.baseSkinSwitch2 == 1 then
        baseSkinVoApi:showSkinPropInfoDialog(item,layerNum+1)
    elseif item.type == "p" and item.id and propCfg["p"..item.id] and propCfg["p"..item.id].useGetBasewall and base.baseWallSwitch == 1 then
        baseSkinVoApi:showSkinPropInfoDialog(item,layerNum+1,nil,"Wall")
    elseif item.type=="wardirect" then
        warDirectorVoApi:showSkillPropInfoSmallDialog(layerNum+1,item)
    elseif item.name then
        if item.key == "energy" then
            propInfoDialog:create(sceneGame,item,layerNum+1,nil, true,nil,addDesc)
        elseif item.type == "aw" then
            propInfoDialog:create(sceneGame,item,layerNum+1,true,nil,addDesc)
        else
            if isHuoxianmingjianggai==true then
                propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,nil,nil,true)                            
            else
                if(isHideInfoPanelNum)then
                    propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc,nil,nil,nil,true)
                else
                    propInfoDialog:create(sceneGame,item,layerNum+1,nil,nil,addDesc)
                end
            end
        end
    end
end

--添加奖励 isAddAexp：是否加军团数据，isfragAndProp：是否加配件碎片和改造道具,不包括成品配件 为true时是加配件碎片和配件道具，不包括成品配件，添加配件通过其他路径，因配件需要后台返回的id
--isAddAlienDailyRes 是否添加每日异星资源数量
function G_addPlayerAward(type,key,id,addValue,isAddAexp,isfragAndProp,isAddAlienDailyRes)
    if addValue and tonumber(addValue) then
        if type=="u" then
            if key then
                if key=="gem" or key=="gems" then
                    playerVoApi:setValue("gems",playerVo["gems"]+tonumber(addValue))
                elseif playerVo[key] then
                    playerVoApi:setValue(key,playerVo[key]+tonumber(addValue))
                end
            end
        elseif type=="p" then
            if id and tonumber(id) then
                if propCfg and propCfg["p"..id] and propCfg["p"..id].notAddBag and propCfg["p"..id].notAddBag==1 then
                else
                    bagVoApi:addBag(tonumber(id),tonumber(addValue))
                end
            end
        elseif type=="o" then
            if id and tonumber(id) then
                tankVoApi:addTank(tonumber(id),tonumber(addValue),true)
            end
        elseif type=="a" and isAddAexp==true then
            if key=="aexp" then
                local selfAlliance=allianceVoApi:getSelfAlliance()
                if selfAlliance then
                    local allianceLv,curExp,curMaxExp,percent=allianceVoApi:getLvAndExpAndPer()

                    local lvCfg=playerCfg["allianceExp"]
                    if curExp+addValue>curMaxExp then
                        if allianceLv+1>allianceVoApi:getMaxLevel() then
                            allianceVoApi:setAllianceLevel(allianceVoApi:getMaxLevel())
                            allianceVoApi:setAllianceExp(tonumber(lvCfg[allianceLv+1]))
                        else
                            allianceVoApi:setAllianceLevel(allianceLv+1)
                            allianceVoApi:setAllianceExp(selfAlliance.exp+addValue)
                        end
                    else
                        allianceVoApi:setAllianceExp(selfAlliance.exp+addValue)
                    end

                    local params={playerVoApi:getUid(),nil,nil,0,selfAlliance.level,selfAlliance.exp,-1}
                    chatVoApi:sendUpdateMessage(9,params,selfAlliance.aid+1)

                end
            end
            if key=="point" then
                local selfAlliance=allianceVoApi:getSelfAlliance()
                if selfAlliance then
                    local point=(selfAlliance.point or 0)+tonumber(addValue)
                    local updateData={point=point}
                    allianceVoApi:formatSelfAllianceData(updateData)

                    local params={playerVoApi:getUid(),nil,nil,nil,nil,nil,nil,point}
                    chatVoApi:sendUpdateMessage(9,params,selfAlliance.aid+1)
                end
            end
        elseif type=="e" and isfragAndProp==true then
            local fragment={}
            local props={}
            eType=string.sub(key,1,1)
            if eType=="f" then
                fragment[id]=tonumber(addValue)
            elseif eType=="p" then
                props[id]=tonumber(addValue)
            end
            local accessory={fragment=fragment,props=props}
            accessoryVoApi:addNewData(accessory)
        elseif type=="r" and base.alien==1 then
            local resNum=alienTechVoApi:getAlienResByType(key)
            alienTechVoApi:setAlienResByType(key,resNum+tonumber(addValue))
            -- 是否添加异星资源
            if isAddAlienDailyRes==nil then
                isAddAlienDailyRes=false
            end
            if isAddAlienDailyRes==true and (key=="r1" or key=="r2" or key=="r3") then
                local resDailyNum=alienTechVoApi:getAlienDailyResByType(key)
                if resDailyNum then
                    alienTechVoApi:setAlienDailyResByType(key,resDailyNum+tonumber(addValue))
                end
            end
        elseif type=="f" then
            if heroEquipVoApi and (key=="e1" or key=="e2" or key=="e3") then
                heroEquipVoApi:addEquipXp(key,addValue)
            end
        elseif type=="m" then -- 军事演习 竞技勋章（type m, key p）
            if arenaVoApi then
                arenaVoApi:addPoint(addValue)
            end 
        elseif type=="n" then -- 远征 远征积分（type n, key p）
            if expeditionVoApi then
                expeditionVoApi:addPoint(addValue)
            end
        elseif type=="se" or type=="se2" then -- 超级装备
            superEquipVoApi:addSuperEquip(key, addValue)

        elseif type=="aw" then --异星武器和碎片通过id是"aw1"还是"af1"进行区别如果是武器aw,那么需要传入等级和强化等级，如果不传默认都是0
            alienWeaponVoApi:addWeaponOrFragment(key,addValue)
        elseif type=="am" then -- 装甲矩阵
            if key=="exp" then -- 装甲 经验前台自己添加
                if armorMatrixVoApi and armorMatrixVoApi.addArmorExp then
                    armorMatrixVoApi:addArmorExp(addValue)
                end
            end
        elseif type=="aj" then
            alienWeaponStoneVoApi:addStoneData(key,addValue)
        elseif type=="pl" then --空中打击系统
            local eType=string.sub(key,1,1)
            if eType=="s" then
                if planeVoApi and planeVoApi.addSkill then
                    planeVoApi:addSkill(key,addValue)
                end
            end
        elseif type=="tac" then--战术组件
            if key == "exp" then--战术组件经验
                tacticalVoApi:addExp(addValue)
            else
                local eType=string.sub(key,1,1)
                if eType == "r" then 
                    tacticalVoApi:addPropNumByType(key,addValue)
                elseif eType == "d" then
                    tacticalVoApi:addChipFragmentNum(key,addValue)
                end
            end 
        elseif type=="boatskin" then
            local eType=string.sub(key,1,1)
            if eType=="b" then
                boatSkinVoApi:addPropNumByKey(key,addValue)
            end
        elseif type=="adj" then
            -- local eType=string.sub(key,1,1)
            -- if eType == "p" then -- 更新碎片数量
            --     heroAdjutantVoApi:addPropNumByKey(key,addValue)
            -- else
                heroAdjutantVoApi:setAdjutantNum(key,addValue)
            -- end
        elseif type=="uniadj" then -- 副官万能碎片
            local eType=string.sub(key,1,1)
            if eType == "p" then -- 更新碎片数量
                heroAdjutantVoApi:addPropNumByKey(key,addValue)
            end
        elseif type=="at" then
            aiTroopsVoApi:setBagNum(key, addValue)
        elseif type=="ad" then
            if key=="r8" then
                allianceDomainVoApi:addNewResR8(addValue)
            end
        elseif type=="minister" then
            heroMinisterVoApi:setBagNum(key, addValue)
        elseif type=="aum" then
            armyUniformVoApi:addPropByKey(key, addValue)
        elseif type=="formation" then
            armyFormationVoApi:addPropByKey(type, key, addValue)
        elseif type == "fhj" then
            acFhjtbVoApi:addAcItem(type, key, addValue)
        elseif type == "jszlg" then
            acJszlgVoApi:addAcItem(key, addValue)
        elseif type == "lhdk" and acLhdkVoApi then
            acLhdkVoApi:addAcItem(key, addValue)
        elseif type == "zhp" then
            acZhpVoApi:addAcItem(key,addValue)
        elseif type == "cskf" then
            acCskfVoApi:addAcItem(key, addValue)
        elseif type == "command" or type == "comd" then
            coordinationCommandVoApi:addItemNum(key, addValue)
        elseif type == "mecha" then
            mechaVoApi:setPropNum(key, addValue)
        elseif type == "warTech" then
            warTechVoApi:updatePropNum(key, addValue)
        elseif type == "drt" then
            dockRefitVoApi:updatePropNum(key, addValue)
        elseif type == "yzrq" then
            local acVo = activityVoApi:getActivityVo("yzrq")
            if acVo then
                acVo:addItem(key, addValue)
            end
        elseif type == "dxwj" and acDxwjVoApi then
            acDxwjVoApi:addProp(key, addValue)
        elseif type == "dmt" then
            dormitoryVoApi:addProp(key, addValue)
        elseif type == "lhgf" then
            local acVo = activityVoApi:getActivityVo("lhgf")
            if acVo and acLhgfVoApi then
                acLhgfVoApi:addPropNum(key, addValue)
            end
        elseif type == "xyc" then
            local acVo = activityVoApi:getActivityVo("xyc")
            if acVo and acXycVoApi then
                acXycVoApi:addPropNum(key, addValue)
            end
        elseif type == "shiparc" then
            shipArcVoApi:addProp(key, addValue)
        elseif type == "spy" then -- 间谍系统道具
            if spyVoApi:isOpen(false) == true then
                spyVoApi:setPropNum(key, addValue)
            end
        elseif type == "gdxy" then
            local acVo = activityVoApi:getActivityVo("gdxy")
            if acVo and acGdxyVoApi then
                acGdxyVoApi:addPropNum(key, addValue)
            end
        end
    end
end

-- bgLayer:第二页如果有已卸载的物品图标资源调用报错,则需要传入动画播放对象并在资源卸载时控制动画停止.
function G_showRewardTip(award,isShow,onlyReward,titleStr,isNewType,bgLayer)
    if isShow==nil then
        isShow=true
    end
    if isNewType==nil then
        isNewType=true
    end
    if G_isLongLanguage()==true then
        isNewType=false
    end
    local str = ""
    if award and SizeOfTable(award)>0 then

        -- 使用面板提示（奖励图标+奖励名称+奖励数量）这种优化后的新格式
        if isShow and isNewType == false then
            smallDialog:showGetRewardTipsDialog(award,titleStr)
            do
              return
            end
        end

        if onlyReward==true then
        else
            str = getlocal("daily_lotto_tip_10")
        end
        for k,v in pairs(award) do
            local nameStr=v.name
            if v.type=="c" then
                nameStr=getlocal(v.name,{v.num})
            end
            if k==SizeOfTable(award) then
                if (v.type=="e" and v.eType=="a") or (v.type=="h" and v.eType=="h") or v.num==0 then
                    str = str .. nameStr
                else
                    str = str .. nameStr .. " x" .. v.num
                end
            else
                if (v.type=="e" and v.eType=="a") or (v.type=="h" and v.eType=="h") or v.num==0 then
                    str = str .. nameStr .. ","
                else
                    str = str .. nameStr .. " x" .. v.num .. ","
                end
            end
        end
    end
    if isShow and str and str~="" then
        if isNewType==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28,nil,nil)
        elseif award and SizeOfTable(award)>5 then
            local showAward={}
            local awardNum=SizeOfTable(award)
            local num=math.ceil(awardNum/5)
            local acArr=CCArray:create()
            for i=1,awardNum do
                local index=math.ceil(i/5)
                if showAward[index]==nil then
                    showAward[index]={}
                end
                table.insert(showAward[index],award[i])
            end
            for k,v in pairs(showAward) do
                local award1=v
                local function showTip()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28,nil,nil,nil,award1)
                end
                local callFunc=CCCallFunc:create(showTip)
                acArr:addObject(callFunc)
                if k<num then
                    local delay=CCDelayTime:create(1.5)
                    acArr:addObject(delay)
                end
            end
            local seq=CCSequence:create(acArr)
            if bgLayer and tolua.cast(bgLayer,"CCSprite") then 
                bgLayer:runAction(seq)
            else
                sceneGame:runAction(seq)
            end
            
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28,nil,nil,nil,award)
        end
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
    end 
    return str
end
function G_showRewardStr(award)
    local str = ""
    if award and SizeOfTable(award)>0 then
        str = getlocal("daily_lotto_tip_10")
        for k,v in pairs(award) do
            local nameStr=v.name
            if v.type=="c" then
                nameStr=getlocal(v.name,{v.num})
            end
            if k==SizeOfTable(award) then
                str = nameStr .. " x" .. v.num
            else
                str = nameStr .. " x" .. v.num .. ","
            end

        end
    end
    return str
end

function DailyUpdateTime()
    local today = os.date("*t")
    local dailyTs = os.time({year=today.year, month=today.month, day=today.day, hour=0,min=0,sec=0})
    return dailyTs
end

--邮件拉数据
function G_updateEmailList(type,callbackHandler,ifShowLoading)
    if type~=nil then
        local function emailListCallback(fn,data)
            local success,retTb=base:checkServerData(data)
            if success==true then
                if callbackHandler~=nil then
                    callbackHandler(retTb)
                end
            end
        end
        local flag=emailVoApi:getFlag(type)
        if flag==nil or flag==-1 then
            socketHelper:emailList(type,0,0,emailListCallback,1)
        else
            local mineid,maxeid=emailVoApi:getMinAndMaxEid(type)
            socketHelper:emailList(type,mineid,maxeid,emailListCallback,nil,ifShowLoading)
        end
    end
end

--icon加背景
function GetBgIcon(icon,callback,iconBackSp,iconSize,bgSize)
    
    local iconSp=CCSprite:createWithSpriteFrameName(icon)
    if iconSize then
        iconSp:setScale(iconSize/iconSp:getContentSize().width)
    end
    if iconBackSp~=nil then
        local iconBg
        if callback~=nil then
            iconBg=LuaCCSprite:createWithSpriteFrameName(iconBackSp,callback)
        else
            iconBg=CCSprite:createWithSpriteFrameName(iconBackSp)
        end
        iconSp:setPosition(getCenterPoint(iconBg))
        iconBg:addChild(iconSp)
        if bgSize then
            iconBg:setScale(bgSize/iconBg:getContentSize().width)
        else
            iconBg:setScale(1)
        end
        return iconBg,iconSp
    else
        local iconBg
        if callback~=nil then
            iconBg=LuaCCSprite:createWithSpriteFrameName("iconBg_blue.png",callback)
        else
            iconBg=CCSprite:createWithSpriteFrameName("iconBg_blue.png")
        end
        iconSp:setPosition(getCenterPoint(iconBg))
        iconBg:addChild(iconSp)
        if bgSize then
            iconBg:setScale(bgSize/iconBg:getContentSize().width)
        else
            iconBg:setScale(1)
        end
        return iconBg,iconSp
    end
end

--根据岛屿类型取岛屿名字
-- aName：军团名称
function G_getIslandName(islandType,name,rebelLv,rebelID,addLv)
    local islandName=""
    if islandType>=0 and islandType<6 then
        islandName=getlocal("world_island_"..tostring(islandType))
    elseif islandType==6 and name~=nil then
        islandName=name
    elseif islandType==7 and rebelLv and rebelID then
        if addLv==nil then
            addLv=true
        end
        islandName=rebelVoApi:getRebelName(rebelLv,rebelID,addLv)
    elseif islandType == 8 and rebelLv then--rebelLv存储试炼目标点的等级
        islandName=heroTrialVoApi:getAttackSoltName(rebelLv,addLv)
    elseif islandType==9 and name then
        local tmpName = tonumber(RemoveFirstChar(name))
        if tmpName and tmpName>=1 and tmpName<=9 then
            islandName = allianceDomainVoApi:getBuildNameForWorld(name)
        else
            islandName = getlocal("allianceDomain_mini_map_domain")
        end
        if addLv then
            islandName = islandName..G_LV()..addLv
        end
    elseif islandType==G_landType_omegaTeam then
        islandName = omegaTeamVoApi:getOmegaTeamName()
    elseif islandType==G_landType_YbtzBoss then
        islandName = getlocal("ybtz_lb_bName")
    end
    return islandName
end

function G_isIpaid()
    if G_VisibleSize.height==960 and G_VisibleSize.width==640 then
        return true
    end
    return false
end

function G_isIphoneX()
    if G_VisibleSize.height==1250 and G_VisibleSize.width==640 then
        return true
    end
    return false
end

function G_isIphone5()
    if G_VisibleSize.height==1136 and G_VisibleSize.width==640 then
        return true
    end
    return false
end

-- 全局的超时回调，防止sync接口重复请求
function G_SyncTimeOutCallBack()
    G_syncRequestFlag = nil
end

function G_SyncData(callbackHandler)
    if G_syncRequestFlag == true then
        if (base.serverTime - base.lastSyncTime) >= 60 then -- G_syncRequestFlag的逻辑,不会卡住，每1分钟的同步数据请求
            G_syncRequestFlag = nil
        else
            if callbackHandler then
                callbackHandler()
            end
            do return end
        end
    end
    local function userSyncCallBack(fn,data)
        local success,retTb=base:checkServerData(data)
        if success==true then
            if callbackHandler~=nil then
                callbackHandler(retTb)
            end
            G_syncRequestFlag = nil
        end
    end
    base.lastSyncTime=base.serverTime
    socketHelper:userSync(userSyncCallBack)
    G_syncRequestFlag = true -- 已发送请求，等回调函数重置为false
end

function G_checkClickEnable(time)
    local t = time or 600
    if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=t then
        return false
    else
        return true
    end
end

function G_pushMessage(msg,fireDate,key,tag)
    require "luascript/script/game/gamemodel/push/pushController"
    if(pushController:checkPushServiceVersion()~=1)then
        do return end
    end
    if G_NoOpenPush()==false then
        do return end
    end
    local energyNoticeFlag= CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_energyFull")
    local produceNoticeFlag=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_jobDown")
    local wholeNoticeFlag=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_pushWhole")
    local needNotice=false
    if  tag==G_protectTag then
        needNotice=true
    end

    if energyNoticeFlag==0 or energyNoticeFlag==2 then
          if  tag==G_EnergyFullTag then
               needNotice=true
          end
    end
    local table={1,2,3,4,5}
    
    if produceNoticeFlag==0 or produceNoticeFlag==2 then
          for k,v in pairs(table) do
            if tag==v then
                needNotice=true

            end
          end
    end
    if wholeNoticeFlag==0 or wholeNoticeFlag==2 then
        if  tag==G_timeTag or tag==G_timeTag2 then
               needNotice=true
        end
    end
    if tag==G_boatRaceStartTag1 or tag==G_boatRaceStartTag2 then
        local flag=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_pushBoatRace")
        if flag==0 or flag==2 then
            needNotice=true
        end
    end
    if needNotice==true then
        deviceHelper:pushMessage(msg,fireDate,key,tag)
    end
end

function G_cancelPush(key,tag)
    deviceHelper:cancelPushByKey(key,tag)
end

--获取系统默认设置语言
function G_getOSCurrentLanguage()
    local tmpTb={}
    tmpTb["action"]="getDeviceLanguage"
    local cjson=G_Json.encode(tmpTb)
    return G_accessCPlusFunction(cjson)
end

--点击游客登录
function G_setGuestLogin()
    if G_loginType==2 or G_loginType==3 then
        local uNameGuid=CCUserDefault:sharedUserDefault():getStringForKey(G_local_guestAccount)
        if uNameGuid=="" then
            uNameGuid=G_getGuid()
        end
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_username,uNameGuid)
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_guestAccount,uNameGuid)
        G_setLocalTankPwd("123456")
        CCUserDefault:sharedUserDefault():flush()
    elseif G_loginType==1 then
        local uNameGuid=CCUserDefault:sharedUserDefault():getStringForKey(G_local_username)
        if uNameGuid=="" then
            uNameGuid=G_getGuid()
            CCUserDefault:sharedUserDefault():setStringForKey(G_local_username,uNameGuid)
            CCUserDefault:sharedUserDefault():flush()
        end
        G_setLocalTankUserName(uNameGuid)
        G_setLocalTankPwd("123456")
    end
end

function G_getTankUserName()
     
       if PlatformManage~=nil then--判断不同的平台 加载不同的loginScene-----"0":appstore "1":快用 "2":yeahmobi "qihoo":360平台

                if platCfg.platCfgUsePlatUid[G_curPlatName()]~=nil then
                       do
                            return   base.platformUserId
                       end
                end
       end

                local tankUserName
                tankUserName=CCUserDefault:sharedUserDefault():getStringForKey(G_local_username)
                if tankUserName=="" then
                        tankUserName=G_getGuid()
                        CCUserDefault:sharedUserDefault():setStringForKey(G_local_username,tankUserName)
                        CCUserDefault:sharedUserDefault():setStringForKey(G_local_guestAccount,tankUserName)
                        CCUserDefault:sharedUserDefault():flush()
                end
                return tankUserName
     
     --[[
     local tankUserName=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_username)) --优先取临时记录的用户
     if tankUserName=="" then
            local deviceName=deviceHelper:getUserName()
            local allDeviceNames=Split(deviceName,",")
            if allDeviceNames[1]~=nil and allDeviceNames[1]~="" then
                tankUserName=allDeviceNames[1]
            else
                tankUserName=deviceHelper:guid()
                deviceHelper:setUserName(tankUserName..",") --存入机器
            end
            CCUserDefault:sharedUserDefault():setStringForKey(G_local_username,tankUserName)
            CCUserDefault:sharedUserDefault():flush()
     end
     return tankUserName
     ]]
end

--[[
        function G_setTankUserName(username)
                    if username~=nil and username~="" then
                        CCUserDefault:sharedUserDefault():setStringForKey(G_local_username,username)
                        CCUserDefault:sharedUserDefault():flush()
                        username=deviceHelper:getUserName()..username..","
                        deviceHelper:setUserName(username)
                    end
        end
 ]]

function G_setLocalTankUserName(username)
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_username,username)
        CCUserDefault:sharedUserDefault():flush()
end

function G_setLocalTankPwd(password)
    if password~=nil and password~="" then
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_userpassword,password)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function G_getTankUserPassWord()
     local tankUserPassword=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_userpassword)) --优先取临时记录的用户
     
     if tankUserPassword=="" then
            tankUserPassword="123456"
            CCUserDefault:sharedUserDefault():setStringForKey(G_local_userpassword,tankUserPassword)
            CCUserDefault:sharedUserDefault():flush()
     end
     return tankUserPassword
end

--[[
        function G_setTankUserPassWord(password)
            if password~=nil and password~="" then
                CCUserDefault:sharedUserDefault():setStringForKey(G_local_userpassword,password)
                CCUserDefault:sharedUserDefault():flush()
            end
        end
]]

function G_changeTankUserPassWord(password)
    G_setLocalTankPwd(password)
end
function G_setTankIsguest(isguest)

    if isguest~=nil then
        CCUserDefault:sharedUserDefault():setStringForKey(G_local_isguest,isguest)
        CCUserDefault:sharedUserDefault():flush()
    end

end

function G_checkBind()
     local deviceName=deviceHelper:getUserName()
     local allDeviceNames=Split(deviceName,",")
     if  #allDeviceNames>=5 then
          return false,allDeviceNames[2]..","..allDeviceNames[3]..","..allDeviceNames[4]
     else
          return true
     end
end

function G_getTankIsguest()
    local isguest
    

    if platCfg.platCfgPlatNoticeIsBind[G_curPlatName()]~=nil then --平台会回传给游戏是否绑定过  不需要自己判断
            isguest=(global.accountIsBind and "0" or "1")
    else

        if platCfg.platCfgPlatAccountMustBind[G_curPlatName()]~=nil  then
            do
                return "0"
            end
        end
        
         if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 or platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then --rayjoy 账号系统
                if base.loginAccountType==0 or base.loginAccountType==1 then
                    do
                        return "0"
                    end
                else
                    do
                        return "1"
                    end
                end
         end
         
         if (G_curPlatName()=="9006001" or G_curPlatName()=="9006002") and  G_loginType==1 and G_loginAccountType==1 then
            do
                return "0"
            end
         end


        local userName=G_getTankUserName()
        if string.len(userName)>=35 then
            isguest="1"
        else

            isguest="0"
        end
    end
    return isguest
end

function G_setIsBind(isbind)
    global.accountIsBind=isbind
    G_bindUserACCount(nil)
end

function G_getIsBind(uname)
    local isbind=0
    

        if platCfg.platCfgPlatNoticeIsBind[G_curPlatName()]~=nil  then --快用平台会回传给游戏是否绑定过  不需要自己判断
            isbind=(global.accountIsBind and 1 or 0)
        else --其它平台需要自己判断
            if platCfg.platCfgPlatAccountMustBind[G_curPlatName()]~=nil then --这些平台只能使用绑定的账号
                do
                    return 1
                end
            end
            
            if platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==8 or platCfg.platCfgLoginSceneBtnType[G_curPlatName()]==9 then --rayjoy 账号系统
                if base.loginAccountType==0 or base.loginAccountType==1 then
                    do
                        return 1
                    end
                else
                    do
                        return 0
                    end
                end
            end
            

            local userName=uname
            if string.len(userName)>=35 then
                isbind=0
            else
                isbind=1
            end
        end
    print("是否绑定过",isbind)
    return isbind
end

function G_setPayment(payment)
    if payment~=nil then
            CCUserDefault:sharedUserDefault():setStringForKey(G_local_payment,payment)
            CCUserDefault:sharedUserDefault():flush()
    end
end
function G_getPayment()

     local payment=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_payment))
     return payment

end
function G_setPaymentUid(uid)
    if uid~=nil then
            CCUserDefault:sharedUserDefault():setStringForKey(G_local_paymentUid,uid)
            CCUserDefault:sharedUserDefault():flush()
    end
end
function G_getPaymentUid()

     local uid=CCUserDefault:sharedUserDefault():getStringForKey(tostring(G_local_paymentUid))
     return uid

end

function G_isToday(time)
    return (base.serverTime-(G_getWeeTs(time)+24*60*60))<0
    --return (base.serverTime-(time+24*60*60))<0 
end

function G_buyEnergy(layerNum,buyHandler)
    if G_isToday(base.daily_buy_energy.ts)==false then
        base.daily_buy_energy.num=0
    end
    local function addEnergySrue()

            local function buyEnergyHandler(fn,data)
                --local retTb=OBJDEF:decode(data)
                if base:checkServerData(data)==true then
                    if buyHandler ~= nil then
                        buyHandler()
                    end
                    local buyNum = 5
                    if base.upBuyEnergyNum == 1 then
                        buyNum = 10
                    end
                    G_showAddEnergyAciton(buyNum)
                end
            end
            if base.daily_buy_energy.num<playerVoApi:getVipLevel()+1 then
                socketHelper:buyEnergy(buyEnergyHandler)
                
            else
            local textStr=nil;
            if playerVoApi:getVipLevel()==9 then
                textStr=getlocal("energytodaytimeslimite2")
             else
                 textStr=getlocal("energytodaytimeslimite")
             end
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),textStr,nil,layerNum+1)
            end
    end

    local buyNum = 5
    if base.upBuyEnergyNum == 1 then
        buyNum = 10
    end
                         
    if playerVoApi:getGems()>=(base.daily_buy_energy.num+1)*buyNum then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),addEnergySrue,getlocal("dialog_title_prompt"),getlocal("buyEnergy",{(base.daily_buy_energy.num+1)*buyNum,buyNum}),nil,layerNum+1)
    else
        local gemsNum=(base.daily_buy_energy.num+1)*buyNum-playerVoApi:getGems()
        GemsNotEnoughDialog(nil,nil,gemsNum,layerNum+1,(base.daily_buy_energy.num+1)*buyNum)
    end

end

function G_addFlicker(parentBg,scaleX,scaleY,flickerPos,picName,picNum)
    if parentBg then
        local metalSp=tolua.cast(parentBg:getChildByTag(10101),"CCSprite")
        if metalSp~=nil then
            return metalSp
        else
            local pzFrameName="CircleEffect_1.png"
            if picName then
                pzFrameName=picName.."_1.png"
            end
            local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
            local pzArr=CCArray:create()
            local pngNum = 31
            if picNum then
                pngNum = picNum
            end
            for kk=1,pngNum do
                local nameStr="CircleEffect_"..kk..".png"
                if picName then
                    nameStr=picName.."_"..kk..".png"
                end
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    pzArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.03)
            if picName == "circleEffect2" then
                animation:setDelayPerUnit(0.1)
            end
            local animate=CCAnimate:create(animation)
            metalSp:setAnchorPoint(ccp(0.5,0.5))
            if scaleX~=nil then
                --metalSp:setScaleX(1/scaleX)
                metalSp:setScaleX(scaleX)
            end
            if scaleY~=nil then
                --metalSp:setScaleY(1/scaleY)
                metalSp:setScaleY(scaleY)
            end
            if flickerPos then
                metalSp:setPosition(flickerPos)
            else
                metalSp:setPosition(getCenterPoint(parentBg))
            end
            metalSp:setTag(10101)
            parentBg:addChild(metalSp,4)

            if picName == "circleEffect2" then
                local blendFunc=ccBlendFunc:new()
                blendFunc.src=GL_SRC_ALPHA
                blendFunc.dst=GL_ONE
                metalSp:setBlendFunc(blendFunc)
            end

            local repeatForever=CCRepeatForever:create(animate)
            metalSp:runAction(repeatForever)            
            return metalSp
        end
    end
end
function G_addFlickerByTimes(parentBg,scaleX,scaleY,flickerPos,times)
    if parentBg then
        local pzFrameName="CircleEffect_1.png"
        local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        local pngNum = 31
        for kk=1,pngNum do
            local nameStr="CircleEffect_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.03)
        local animate=CCAnimate:create(animation)
        metalSp:setAnchorPoint(ccp(0.5,0.5))
        if scaleX~=nil then
            --metalSp:setScaleX(1/scaleX)
            metalSp:setScaleX(scaleX)
        end
        if scaleY~=nil then
            --metalSp:setScaleY(1/scaleY)
            metalSp:setScaleY(scaleY)
        end
        if flickerPos then
            metalSp:setPosition(flickerPos)
        else
            metalSp:setPosition(getCenterPoint(parentBg))
        end
        metalSp:setTag(10101)
        parentBg:addChild(metalSp,4)

        local function realClose()
            metalSp:removeFromParentAndCleanup(true)
        end
        base:removeFromNeedRefresh(self) --停止刷新
        local fc= CCCallFunc:create(realClose)
        local repeatForever=CCRepeat:create(animate,times)
        local acArr=CCArray:create()
        acArr:addObject(repeatForever)
        acArr:addObject(fc)
        local seq=CCSequence:create(acArr)
        metalSp:runAction(seq)
        --return metalSp
    end
end

function G_addRectFlicker(parentBg,scaleX,scaleY,flickerPos,lnum, paramTb)
    if parentBg then
        local m_iconScaleX,m_iconScaleY=scaleX,scaleY
        local pzFrameName="RotatingEffect1.png"
        local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=1,20 do
            local nameStr="RotatingEffect"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        metalSp:setAnchorPoint(ccp(0.5,0.5))
        if m_iconScaleX~=nil then
            metalSp:setScaleX(m_iconScaleX)
        end
        if m_iconScaleY~=nil then
            metalSp:setScaleY(m_iconScaleY)
        end
        metalSp:setPosition(ccp(parentBg:getContentSize().width/2,parentBg:getContentSize().height/2))
        if paramTb then
            if paramTb.pos then
                metalSp:setPosition(paramTb.pos)
            end
        end

        metalSp:setTag(10101)
        if lnum==nil then
            lnum=5
        end
        parentBg:addChild(metalSp,lnum)
        local repeatForever=CCRepeatForever:create(animate)
        metalSp:runAction(repeatForever)
        return metalSp

    end
end

function G_addRectFlickerByParticle(parentBg,flickerPos,lnum)
    if parentBg then
        -- 图标加粒子特效
        local flickerParticle = CCParticleSystemQuad:create("public/superEquip/superEquipGetFree.plist")
        flickerParticle:setPositionType(kCCPositionTypeFree)
        flickerParticle:setAutoRemoveOnFinish(true) -- 自动移除
        flickerParticle:setPosition(ccp(0,parentBg:getContentSize().height))
        local moveTo1 = CCMoveTo:create(0.2,CCPointMake(parentBg:getContentSize().width,parentBg:getContentSize().height))
        local moveTo2 = CCMoveTo:create(0.2,CCPointMake(parentBg:getContentSize().width,0))
        local moveTo3 = CCMoveTo:create(0.2,CCPointMake(0,0))
        local moveTo4 = CCMoveTo:create(0.2,CCPointMake(0,parentBg:getContentSize().height))
        flickerParticle:setTag(10101)
        if lnum==nil then
            lnum=5
        end
        parentBg:addChild(flickerParticle,lnum)
        local acArr = CCArray:create()
        acArr:addObject(moveTo1)
        acArr:addObject(moveTo2)
        acArr:addObject(moveTo3)
        acArr:addObject(moveTo4)
        local seq = CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        flickerParticle:runAction(repeatForever)
        return flickerParticle

    end
end

function G_addRectFlickerSec(parentBg,rate,lNum,subWidth,subHeight)
    if parentBg then
        local curRate = 12
        if rate then
            curRate = rate
        end
        local acBgNum = 5
        if lNum then
            acBgNum = lNum
        end
        local curSubWidth = 10
        local curSubHeight = 10
        if subWidth then
            curSubWidth = subWidth
        end
        if subHeight then
            curSubHeight = subHeight
        end
        local whiNumA = 1 --控制粒子动画的走向
        local whiNumB = 1

        local flyingParticle = "public/superEquip/superEquipGetFree.plist"
        local flyingA = CCParticleSystemQuad:create(flyingParticle)
        flyingA:setPositionType(kCCPositionTypeFree)
        local flyingB = CCParticleSystemQuad:create(flyingParticle)
        flyingB:setPositionType(kCCPositionTypeFree)
        local function noData( )  end
        local acBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),noData)
        acBg:setAnchorPoint(ccp(0.5,0.5))
        acBg:setOpacity(0)
        acBg:setTag(10101)

        acBg:setContentSize(CCSizeMake(parentBg:getContentSize().width-curSubWidth,parentBg:getContentSize().height-curSubHeight))
        acBg:setPosition(getCenterPoint(parentBg))
        parentBg:addChild(acBg,acBgNum)

        flyingA:setPosition(ccp(0,acBg:getContentSize().height))
        flyingB:setPosition(ccp(acBg:getContentSize().width,0))
        acBg:addChild(flyingA)
        acBg:addChild(flyingB)
        local function flyingMoving( )
            -- print("why????----->whiNumA",whiNumA)
            if whiNumA ==1 then
                if flyingA:getPositionX()+curRate >= acBg:getContentSize().width then
                    flyingA:setPosition(ccp(acBg:getContentSize().width,acBg:getContentSize().height))
                    whiNumA = 2
                else
                    flyingA:setPosition(ccp(flyingA:getPositionX()+curRate,acBg:getContentSize().height))
                end
            elseif whiNumA ==2 then
                if flyingA:getPositionY()-curRate <= 0 then
                    flyingA:setPosition(ccp(acBg:getContentSize().width,0))
                    whiNumA = 3
                else
                    flyingA:setPosition(ccp(acBg:getContentSize().width,flyingA:getPositionY()-curRate))
                end
            elseif whiNumA ==3 then
                if flyingA:getPositionX()-curRate <= 0 then
                    flyingA:setPosition(ccp(0,0))
                    whiNumA = 4
                else
                    flyingA:setPosition(ccp(flyingA:getPositionX()-curRate,0))
                end
            else
                if flyingA:getPositionY()+curRate >= acBg:getContentSize().height then
                    flyingA:setPosition(ccp(0,acBg:getContentSize().height))
                    whiNumA = 1
                else
                    flyingA:setPosition(ccp(0,flyingA:getPositionY()+curRate))
                end
            end

            if whiNumB ==1 then
                if flyingB:getPositionX()-curRate <= 0 then
                    flyingB:setPosition(ccp(0,0))
                    whiNumB = 2
                else
                    flyingB:setPosition(ccp(flyingB:getPositionX()-curRate,0))
                end
            elseif whiNumB ==2 then
                if flyingB:getPositionY()+curRate >= acBg:getContentSize().height then
                    flyingB:setPosition(ccp(0,acBg:getContentSize().height))
                    whiNumB = 3
                else
                    flyingB:setPosition(ccp(0,flyingB:getPositionY()+curRate))
                end
            elseif whiNumB ==3 then
                if flyingB:getPositionX()+curRate >= acBg:getContentSize().width then
                    flyingB:setPosition(ccp(acBg:getContentSize().width,acBg:getContentSize().height))
                    whiNumB = 4
                else
                    flyingB:setPosition(ccp(flyingB:getPositionX()+curRate,acBg:getContentSize().height))
                end
            else
                if flyingB:getPositionY()-curRate <= 0 then
                    flyingB:setPosition(ccp(acBg:getContentSize().width,0))
                    whiNumB = 1
                else
                    flyingB:setPosition(ccp(acBg:getContentSize().width,flyingB:getPositionY()-curRate))
                end
            end
        end

        local delay=CCDelayTime:create(0.05)
        local callFunc=CCCallFuncN:create(flyingMoving)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        acBg:runAction(repeatForever)

        return acBg
    end
end

-- 添加动画到parentBg的下层
function G_addFlickerBelow(parentBg,scaleX,scaleY,flickerPos)
    if parentBg then
        local pzFrameName="below_light_1.png"
        local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local rotate = CCRotateBy:create(1,90)
        local fadeOut = CCFadeTo:create(0.5,125)
        local fadeIn = CCFadeTo:create(0.5,255)
        local fadeSeq = CCSequence:createWithTwoActions(fadeOut,fadeIn)
        local acArr = CCArray:create()
        acArr:addObject(rotate)
        acArr:addObject(fadeSeq)
        local spawn = CCSpawn:create(acArr)
        metalSp:setAnchorPoint(ccp(0.5,0.5))
        if scaleX~=nil then
            metalSp:setScaleX(scaleX)
        end
        if scaleY~=nil then
            metalSp:setScaleY(scaleY)
        end
        if flickerPos then
            metalSp:setPosition(flickerPos)
        else
            metalSp:setPosition(getCenterPoint(parentBg))
        end
        metalSp:setTag(10101)
        parentBg:addChild(metalSp,-1)
        local repeatForever=CCRepeatForever:create(spawn)
        metalSp:runAction(repeatForever)
        return metalSp
    end
end

function G_addLevelUpFlicker(parentBg,scaleX,scaleY,flickerPos,lnum)
    if parentBg then
        local m_iconScaleX,m_iconScaleY=scaleX,scaleY
        local pzFrameName="levelUp_1.png"
        local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=1,23 do
            local nameStr="levelUp_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        metalSp:setAnchorPoint(ccp(0.5,0.5))
        if m_iconScaleX~=nil then
            metalSp:setScaleX(m_iconScaleX)
        end
        if m_iconScaleY~=nil then
            metalSp:setScaleY(m_iconScaleY)
        end
        metalSp:setPosition(ccp(parentBg:getContentSize().width/2,parentBg:getContentSize().height/2))
        metalSp:setTag(10101)
        if lnum==nil then
            lnum=5
        end
        parentBg:addChild(metalSp,lnum)
        --local repeatForever=CCRepeatForever:create(animate)
        local fadeOut = CCFadeOut:create(0.1)
        local seq = CCSequence:createWithTwoActions(animate,fadeOut)
        metalSp:runAction(seq)
        return metalSp

    end
end

function G_removeFlicker(parentBg)
    if parentBg~=nil then
        local temSp=tolua.cast(parentBg,"CCNode")
        local metalSp=nil;
        if temSp~=nil then
            metalSp=tolua.cast(temSp:getChildByTag(10101),"CCSprite")
        end
        if metalSp~=nil then
            metalSp:removeFromParentAndCleanup(true)
            metalSp=nil
        end
    end
end

function G_movePointToScreenCenter(scene,sceneobj,aimpoint,callback)

     
     local aimx=-(aimpoint.x*scene.minScale-G_VisibleSize.width/2)
     local aimy=-(aimpoint.y*scene.minScale-G_VisibleSize.height/2)
     
     local ampt=scene:checkBound(CCPointMake(aimx,aimy))
     local function moveCallBack()
         print("callback",callback)
         if callback then
            callback()
         end
     end

     local moveTo=CCMoveTo:create(0.3,ampt)
     local callFunc=CCCallFunc:create(moveCallBack)
     local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
     sceneobj:runAction(seq)

end

--当天零点的时间戳
function G_getWeeTs(ts)
    local ts = ts or -1
    local timezone=tonumber(base.curTimeZone)
    ts=tonumber(ts)
    --[[
    --2018冬令时修正
    if( G_curPlatName()=="0" or G_curPlatName()=="9005001" or G_curPlatName()=="9005002") then
        --如果要算的时间段处于夏令时阶段而当前是冬令时，那么就要按夏令时的规则来。另外服务器可能会记录一些零点时间戳，要排除当天的零点时间戳
        if(ts>=1521939600 and ts<=1540688400 and ts~=1540681200 and tonumber(base.curTimeZone)==1)then
            timezone=tonumber(base.curTimeZone) + 1
        --如果要算的时间段处于冬令时阶段而当前是夏令时，那么就要按冬令时的规则。另外服务器可能会记录一些零点时间戳，要排除当天的零点时间戳
        elseif(ts>=1509238800 and ts<=1521939600 and ts~=1521928800 and tonumber(base.curTimeZone)==2)then
            timezone=tonumber(base.curTimeZone) - 1
        end
    end
    --]]
    local result = ts-((ts+timezone*3600)%86400)
    return result
end

--当天零点的时间戳推送用
function G_getWeeTsPush(ts)
    local ts = ts-(ts%86400)
    return ts
end

--判断ts1和ts2是否在同一周内：true 是，false 否
function G_getWeekDay(ts1,ts2,isTimeZone)
    local dayTs=G_getWeeTs(ts1)
    local weekTs=ts1%(7*86400)
    local week=math.floor(weekTs/86400)
    local weekDay=week+4    --1970年1月1日是星期四
    if weekDay>7 then  
        weekDay=weekDay-7
    end
    local monday0Ts=dayTs-(weekDay-1)*86400
    local nextMonday0Ts=monday0Ts+7*86400
    if isTimeZone then
        if (ts2+base.curTimeZone*3600)>monday0Ts and (ts2+base.curTimeZone*3600)<nextMonday0Ts then
            return true
        else
            return false
        end
    else
        if ts2>monday0Ts and ts2<nextMonday0Ts then
            return true
        else
            return false
        end
    end
end
--取到通讯录名单
function G_getMailList()
    local blackTb={}
    blackTb = G_clone(friendMailVoApi:getFriendTb())
    -- 处理格式
    for k,v in pairs(blackTb) do
        v.name = v.nickname
    end
    return blackTb
end


--取到聊天黑名单
function G_getBlackList()
    local blackTb={}
    local keyNew="chat_"..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
    local allValueNew=CCUserDefault:sharedUserDefault():getStringForKey(keyNew)
    if allValueNew == "" then
        local key="chat_"..tostring(playerVoApi:getUid())..tostring(playerVoApi:getPlayerName())..tostring(base.curZoneID)
        local allValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if allValue ~= "" then
            allValueNew = allValue
            CCUserDefault:sharedUserDefault():setStringForKey(keyNew,allValue)
            CCUserDefault:sharedUserDefault():setStringForKey(key,"")
            CCUserDefault:sharedUserDefault():flush()
        end
    end


    if allValueNew~="" then
        local valueTb=Split(allValueNew,"rayjoy")
        for k,v in pairs(valueTb) do
            if v~="" then
                local vTb=Split(v,"_")
                local insertTb={}
                local nameStr=""
                for j=1,SizeOfTable(vTb)-1,1 do
                    nameStr=nameStr.."_"..vTb[j]
                end
                nameStr=RemoveFirstChar(nameStr)
                insertTb.name=nameStr
                insertTb.uid=vTb[SizeOfTable(vTb)]
                table.insert(blackTb,insertTb)
            end
        end
    end
    local blackTb1={}
    for k,v in pairs(blackTb) do
        if v~="" then
            table.insert(blackTb1,v)
        end
    end
    return blackTb1

end
--聊天黑名单本地存储
function G_saveNameAndUidInBlackList(tb)
    
    if SizeOfTable(G_getBlackList())>G_blackListNum then
         smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("blackListMax"),28)

        do
            return false
        end

    end

    local uName=tb.name
    local uid=tb.uid
    
    local blackValue=uName.."_"..uid
    local setValue=""

    local keyNew="chat_"..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
    local allValueNew=CCUserDefault:sharedUserDefault():getStringForKey(keyNew)
    if allValueNew == "" then
        local key="chat_"..tostring(playerVoApi:getUid())..tostring(playerVoApi:getPlayerName())..tostring(base.curZoneID)
        local allValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if allValue ~= "" then
            allValueNew = allValue
            CCUserDefault:sharedUserDefault():setStringForKey(key,"")
        end
    end
    setValue=allValueNew.."rayjoy"..blackValue

    CCUserDefault:sharedUserDefault():setStringForKey(keyNew,setValue);
    CCUserDefault:sharedUserDefault():flush();

    if platCfg.platCfgChatBanSpeak[G_curPlatName()]~=nil then
        if G_isHasAddToTodayBlackList(uid)==false then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    G_addToTodayBlackList(uid)
                end
            end
            socketHelper:userAddblack(uid,callback)
        end
    end

    return true

end
--从黑名单中移除
function G_removeMemberInBlackListByUid(uid)
    local keyNew="chat_"..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
    local allValueNew=CCUserDefault:sharedUserDefault():getStringForKey(keyNew)
    if allValueNew == "" then
        local key="chat_"..tostring(playerVoApi:getUid())..tostring(playerVoApi:getPlayerName())..tostring(base.curZoneID)
        local allValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if allValue ~= "" then
            allValueNew = allValue
            CCUserDefault:sharedUserDefault():setStringForKey(key,"")
            CCUserDefault:sharedUserDefault():flush()
        end
    end

    

    if allValueNew~="" then
        local valueTb=Split(allValueNew,"rayjoy")
        for k,v in pairs(valueTb) do
            if v~="" then
                local vTb=Split(v,"_")
                if tostring(uid)==vTb[SizeOfTable(vTb)] then
                    table.remove(valueTb,k)
                end
            end
        end
        local valueStr=""
        for k,v in pairs(valueTb) do
            if v~=nil and v~="" then
                valueStr=valueStr.."rayjoy"..v
            end
        end
        CCUserDefault:sharedUserDefault():setStringForKey(keyNew,valueStr)
        CCUserDefault:sharedUserDefault():flush()
    end

end

--当天黑名单列表是否已经添加过该玩家
function G_isHasAddToTodayBlackList(uid)
    if uid then
        local keyNew="chatTodayBlackList@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local allValueNew=CCUserDefault:sharedUserDefault():getStringForKey(keyNew)
        if allValueNew == "" then
            local key="chatTodayBlackList@"..tostring(playerVoApi:getUid()).."@"..tostring(playerVoApi:getPlayerName()).."@"..tostring(base.curZoneID)
            local allValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
            if allValue ~= "" then
                allValueNew = allValue
                CCUserDefault:sharedUserDefault():setStringForKey(keyNew,allValue)
                CCUserDefault:sharedUserDefault():flush()
            end
        end

        if allValueNew and allValueNew~="" then
            local valueTb=Split(allValueNew,"_")
            local lastTime=valueTb[1]
            local listStr=valueTb[2]
            if G_isToday(lastTime)==true then
                local vTb=Split(listStr,"@")
                for k,v in pairs(vTb) do
                    if v and v~="" then
                        if tostring(uid)==tostring(v) then
                            do return true end
                        end
                    end
                end
            end
        end
    end
    return false
end
--添加屏蔽玩家到当天黑名单列表
function G_addToTodayBlackList(uid)
    local keyNew="chatTodayBlackList@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local allValueNew=CCUserDefault:sharedUserDefault():getStringForKey(keyNew)
    if allValueNew == "" then
        local key="chatTodayBlackList@"..tostring(playerVoApi:getUid()).."@"..tostring(playerVoApi:getPlayerName()).."@"..tostring(base.curZoneID)
        local allValue=CCUserDefault:sharedUserDefault():getStringForKey(key)
        if allValue ~= "" then
            allValueNew = allValue
            CCUserDefault:sharedUserDefault():setStringForKey(key,"")
            CCUserDefault:sharedUserDefault():flush()
        end
    end
    if allValueNew and allValueNew~="" then
        local valueTb=Split(allValueNew,"_")
        local lastTime=valueTb[1]
        local listStr=valueTb[2]
        if G_isToday(lastTime)==false then
            CCUserDefault:sharedUserDefault():setStringForKey(keyNew,"")
            local valueStr=tostring(base.serverTime).."_"..tostring(uid)
            CCUserDefault:sharedUserDefault():setStringForKey(keyNew,valueStr)
            CCUserDefault:sharedUserDefault():flush()
        else
            if G_isHasAddToTodayBlackList(uid)==true then
                do return false end
            end
            local valueStr=tostring(base.serverTime).."_"..listStr.."@"..tostring(uid)
            CCUserDefault:sharedUserDefault():setStringForKey(keyNew,valueStr)
            CCUserDefault:sharedUserDefault():flush()
        end
    else
        local valueStr=tostring(base.serverTime).."_"..tostring(uid)
        CCUserDefault:sharedUserDefault():setStringForKey(keyNew,valueStr)
        CCUserDefault:sharedUserDefault():flush()
    end
    return true
end

function G_showLoginLoading(timeOut,showAnim,callBack)
    local function tmptick()
        G_cancleLoginLoading()
        if callBack then
            callBack()
        end
        --base:netHandler("",2)
    end
    if global.loginTickHandler~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(global.loginTickHandler)
        global.loginTickHandler=nil
    end

        local timeLen=16
        if timeOut~=nil then
            timeLen=timeOut
        end
        global.loginTickHandler=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmptick,timeLen,false) --15秒超时

    socketHelper:cancleAllWaitQueue()
    global:showLoginLoading(showAnim)
end

function G_cancleLoginLoading()
    if global.loginTickHandler~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(global.loginTickHandler)
        global.loginTickHandler=nil
    end
    global:cancleLoginLoading()
end

-- rebindStatus: unbind=未绑定 bind=绑定
function G_loginGameFromPlatFormByID(isSuccess,pid,token,pname,isBind,parms)
    if isSuccess==true then
        G_showLoginLoading()
        print("登陆成功了de",pid,token,pname)

        
        base.platusername=pname
        if platCfg.platCfgPlatNoticeIsBind[G_curPlatName()]~=nil then
            global.accountIsBind=isBind
        end

        if base.platformUserId==nil  and G_loginAccountType==2 and (G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007012" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023") then
            G_cancleLoginLoading()
            G_bindUserACCount(pid)
            do return end
        end
        
        base.platformUserId=pid
        if G_curPlatName()=="androidtencently" then
            base.token=pname
        else
            base.token=token
        end

        -- print("G_loginGameFromPlatFormByID 打印 parms:")
        -- G_dayin(parms)
        if G_checkPlatIsUs() and parms then
            local jsonParam = G_Json.decode(parms)
            if jsonParam and jsonParam.ext2 then
                playerVoApi:setRebindStatus(jsonParam.ext2)
            end
        end
        
        require "luascript/script/mainloading/mainloading"
        mainloading.needRequestCheck=true
        if parms~=nil then

            if platCfg.platCfgLoginWithParms[G_curPlatName()]~=nil then --efun
                 base.efunLoginParms=parms
            end
        end
        loginScene:loginByPlatAccout(pid,123456)
    else
        print("登陆失败了de",pid,token,pname)
    end
end

function G_exitDialogForAndroid()

    if  G_curPlatName()=="9013002" then
        if(battleScene and battleScene.isBattleing or BossBattleScene and BossBattleScene.isBattleing or newGuidMgr:isNewGuiding() or otherGuideMgr.isGuiding)then
            do return end
        end
        if(G_SmallDialogDialogTb and #G_SmallDialogDialogTb>0)then
            local smallDialog=G_SmallDialogDialogTb[#G_SmallDialogDialogTb]
            if(smallDialog and smallDialog.close)then
                smallDialog:close()
            do return end
        end
        elseif(base and base.commonDialogOpened_WeakTb and #base.commonDialogOpened_WeakTb>0)then
            local commonDialog=base.commonDialogOpened_WeakTb[#base.commonDialogOpened_WeakTb]
            if(commonDialog and commonDialog.close)then
                commonDialog:close()
                do return end
            end
        end
    end

    local function exitSureHandler()
        global.exitForAndroidFlag=0
        deviceHelper:exitGameForAndroid()
    end
    local function cancleExitHandler()
        global.exitForAndroidFlag=0
    end
    if global.exitForAndroidFlag==0  then
        global.exitForAndroidFlag=1
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),exitSureHandler,getlocal("dialog_title_prompt"),getlocal("exitGameSure"),nil,80,nil,nil,cancleExitHandler)
    end
end

function G_sendFeed(feedType,sendFeedHandler,feedChannel)

    local function sendFeedCallback()

        if sendFeedHandler then
    
            sendFeedHandler()
            if G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" or G_curPlatName()=="9014001" or G_curPlatName()=="9014002" or G_curPlatName()=="9014005" then

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
            end
        end
    end
    local title=platFormCfg.feedTitle
    if type(title)==type(table) then
         title=title[G_getCurChoseLanguage()]
    end
    local content=getlocal("feedDesc"..(feedType or 1))
    if G_curPlatName()=="9004032" then --港台隆中分享特殊处理图片和游戏名称
        feedType=5
        title="怒濤指揮官"
    end
    local picUrl=serverCfg.feedPicUrl.."feed"..(feedType or 1)..".png?tt="..math.random(1,10000)
    local gameUrl = ""
    if G_loginType==1 then
        gameUrl=serverCfg.feedGameUrl.."?deeplink=tankwar"
    end
    
    if platCfg.platCfgShareInfoLinkUrl~=nil then
        if platCfg.platCfgShareInfoLinkUrl[G_curPlatName()]~=nil then
            if type(platCfg.platCfgShareInfoLinkUrl[G_curPlatName()])=="table" and platCfg.platCfgShareInfoLinkUrl[G_curPlatName()][G_getCurChoseLanguage()]~=nil then
                gameUrl=platCfg.platCfgShareInfoLinkUrl[G_curPlatName()][G_getCurChoseLanguage()]
            else
                gameUrl=platCfg.platCfgShareInfoLinkUrl[G_curPlatName()]
            end
        end
    end

    if G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
         picUrl = "feed_ru"
    end
    
    if feedChannel~=nil then
    
      local tmpTb={}
      tmpTb["action"]="otherPostFeed"
      tmpTb["parms"]={}
      tmpTb["parms"]["title"]=title
      tmpTb["parms"]["content"]=content
      tmpTb["parms"]["gameUrl"]=G_getIsMustHttps(gameUrl)
      tmpTb["parms"]["picUrl"]=G_getIsMustHttps(picUrl)
      tmpTb["parms"]["channel"]=feedChannel
      tmpTb["parms"]["sendFeedCallback"]=1111
      local cjson=G_Json.encode(tmpTb)
      G_accessCPlusFunction(cjson)
        do return end
    end
    
    if G_isShowShareBtn() then  --facebook平台

        if  FBSdkHelper~=nil then
            FBSdkHelper:postFeed(title,content,G_getIsMustHttps(gameUrl),G_getIsMustHttps(picUrl),sendFeedCallback)
        end
    end

end

--程序进入后台或回来时候调用的方法 参数 1：为进入后台 2：回到游戏
function G_enterBackgroundOrEnterForeground(type)
    if type==1 then
        SimpleAudioEngine:sharedEngine():pauseAllEffects()
        --playerVoApi:enterBack()
        print("enterBackground")
        print("进入后台时当前服务器时间：",base.serverTime)
    elseif type==2 then
        if(base.fleetgo==1)then 
            local acVo = dailyActivityVoApi:getActivityVo("fleetgo")
            acVo.isFromBackground = true
        end
        SimpleAudioEngine:sharedEngine():resumeAllEffects()
        print("EnterForeground")
        print("回到游戏时当前服务器时间：",base.serverTime)
        require "luascript/script/config/gameconfig/dailyAnswerCfg"
        local openTime = meiridatiCfg.openTime[1][1]*60*60+meiridatiCfg.openTime[1][2]*60
        if base.dailychoice==1 and base.datiTime<=G_getWeeTs(base.datiTime)+openTime+20*(meiridatiCfg.choiceTime+meiridatiCfg.resultTime) and base.datiTime-(G_getWeeTs(base.datiTime)+openTime-meiridatiCfg.lastTime)>=0 then
            local function callback(fn,data)
                local ret,sData = base:checkServerData(data)
            end
            socketHelper:dailyAnswerGetNowTime(callback)
        end

        if base.amap==1 or tonumber(base.curZoneID)==1000 then
            if (alienMinesVoApi:checkIsActive()==true and alienMinesVoApi:checkIsActive2()==true) then
                alienMinesVoApi:setallBaseVoExpireTime()
                alienMinesVoApi:setrefreshFlag(true)

            end
        end
    end

end

--同步军团数据！！！！！不许在后面加请求队列！！！！！！
function G_getAlliance(callback)
    if global.hasAllianceFunc==false then
        if callback then
            callback()
        end
        do return end
    end
    local function acceptCallBack(fn,data)
        local ret,JsData=base:checkServerData(data)
        if ret==true then
            if JsData.data.recruit then
                allianceVoApi:initRecritment(JsData.data.recruit)
            end
            if base.allianceFlagSwitch==1 and JsData.data.alliance and JsData.data.alliance.alliance then
                allianceFlagVoApi:initWithData(JsData.data.alliance.alliance.logo)
            end
            if base.allianceDomainSwitch==1 then
                if JsData.data and JsData.data.territory then
                    allianceDomainVoApi:formatData(JsData.data.territory)
                end
            end
            if base.serverWarTeamSwitch==1 then
                G_getServerCfgFromHttp(true)
            end
            if callback then
                callback()
            end
        end
    end
    local aid=nil;
    if allianceVoApi:getSelfAlliance() then
        aid=allianceVoApi:getSelfAlliance().aid
    end
    socketHelper:allianceGet(aid,base.allianceTime,acceptCallBack)
end

--获取活动配置数据 ！！！！！不许在后面加请求队列！！！！！！
function G_getActiveList(callback)
    local function getList(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

            if sData.data.activelist ~= nil then
                activityVoApi:formatActivityListData(sData.data.activelist)
                dailyActivityVoApi:formatActivityListData(sData.data.activelist)
            end

            if sData.data.jblb then
                activityVoApi:requireByType("jblb")
                acJblbVoApi:updateData(sData.data.jblb)
            end

            if(callback)then
                callback()
            end
            
        end
    end
    socketHelper:getActivityList(getList)
end


--获取自动公告信息并弹板
function G_getGMautoNote(showCallBack)

    deviceHelper:luaPrint("G_getGMautoNote  0001")

    local  function initNoteData(fn,noteData)
        local ret,snoteData=base:checkServerData(noteData)
        if ret==true then

            -- 显示弹板公告
            local showNote = snoteData.data.notices
            if showNote ~= nil then
                if base.autonote == 1 and G_noteIsShow ~= true then
                    local zoneId=tostring(base.curZoneID)
                    local gameUid=tostring(playerVoApi:getUid())
                    local settingsKey = "noteshowtype@"..gameUid.."@"..zoneId
                    local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
                    print("settingsValue: ",settingsValue)
                    if settingsValue == "" or tonumber(settingsValue) ~= G_getWeeTs(base.serverTime)then
                        G_noteIsShow = true
                        require "luascript/script/componet/popDialog"
                        local showTitle = G_getMsgByLanguage(showNote.title)
                        local showContent = G_getMsgByLanguage(showNote.content)

                        popDialog:createNote(sceneGame,30,showTitle, showContent, settingsKey, settingsValue)
                    end
                end
            end

            -- 显示指挥中心的led
            local showLED = snoteData.data.notices2
            if showLED ~= nil then
                if showLED.showtype and tonumber(showLED.showtype)==2 then
                    G_mainBaseShowLED = G_getMsgByLanguage(showLED.content)
                    if G_mainBaseShowLED and G_mainBaseShowLED~="" then
                        -- 刷新指挥中心的led
                        if(buildings.allBuildings)then
                            for k,v in pairs(buildings.allBuildings) do
                                if(v:getType()==7)then
                                    -- 显示LED时，2：白天LED 3：夜晚LED
                                    local showFlag = (portScene:checkNightLight()==false and 2 or 3)
                                    v:setSpecialIconVisible(4,true,7,showFlag)
                                    do break end
                                end
                            end
                        end
                    end
                end
            end

            if showCallBack then
                showCallBack()
            end
        end
    end
    socketHelper:noteReadByshowType(initNoteData)
    
deviceHelper:luaPrint("G_getGMautoNote  0002")

    G_getVersionMigrate(false)

    if base.rnRegisterSwitch == 1 and base.rnRegisterAutoSwitch == 1 and base.getRNRegisterReward2 == 0 then
        local settingsKey = "registerAuto@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
        local keys=CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
        local recodeTimes--已弹出次数
        local currentTs = G_getWeeTs(base.serverTime)
        if keys == "" then
            recodeTimes = 0
        else 
            local keysTb=Split(keys,"_")
            if SizeOfTable(keysTb) == 2 then
                local recodeTs = G_getWeeTs(tonumber(keysTb[1]))
                if recodeTs ~= currentTs then
                    recodeTimes = 0
                else
                    recodeTimes = tonumber(keysTb[2])
                end
            end 
        end

        if recodeTimes and recodeTimes < 3 then
            local function refreshRecode()
                recodeTimes = recodeTimes + 1
                CCUserDefault:sharedUserDefault():setStringForKey(settingsKey,currentTs.."_"..recodeTimes)
                CCUserDefault:sharedUserDefault():flush()
            end
            popDialog:createRealName(sceneGame,10,refreshRecode)
        end
    end
end

-- G_Version = 4
--检测是否需要展示版本更细引导
function G_showUpdateGuide()
    -- print("client version update guide",G_Version,base.cfgstrongversion,base.strongversion)
    -- print(base.versionlevel,base.versioncount)
    if(base.gameversion==0)then
        return
    end
    if(playerVoApi:getPlayerLevel()<=base.versionlevel)then
        return
    end

    -- if(G_curPlatName()~="9002002")then
    --     return
    -- end

    if(G_Version<base.cfgstrongversion)then
        -- 本日已显示次数
        local curShowTimes = CCUserDefault:sharedUserDefault():getIntegerForKey("versionUpdateGuideShowTime")
        -- 上次弹板的时间
        local lastShowDay = CCUserDefault:sharedUserDefault():getIntegerForKey("versionUpdateGuideLastShowDay")
        -- 配置的每日弹板次数上限
        local cfgShowTimes = base.versioncount

        -- 跨天则重置本地存储的已显示次数
        if(G_getWeeTs(lastShowDay)~=G_getWeeTs(base.serverTime))then
            curShowTimes = 0
            CCUserDefault:sharedUserDefault():setIntegerForKey("versionUpdateGuideLastShowDay",base.serverTime)
            CCUserDefault:sharedUserDefault():flush()
        end

        -- 已显示次数加1
        -- print(lastShowDay,curShowTimes)
        if(curShowTimes<=cfgShowTimes)then
            curShowTimes = curShowTimes + 1
            CCUserDefault:sharedUserDefault():setIntegerForKey("versionUpdateGuideShowTime",curShowTimes)
            CCUserDefault:sharedUserDefault():flush()
        else
            -- 显示次数用尽
            return
        end

        -- 是否显示引导按钮
        local isShowGuide = true
        if(platCfg["platCfgVersionUpdateShowGuide"][G_curPlatName()] and platCfg["platCfgVersionUpdateShowGuide"][G_curPlatName()]==0)then
            isShowGuide = false
        end

        require "luascript/script/game/scene/gamedialog/versionUpdateGuide"
        local td = versionUpdateGuide:new()
        td:init(3,sceneGame,false,isShowGuide)
    elseif(G_Version>=base.cfgstrongversion and base.strongversion<base.cfgstrongversion)then
        require "luascript/script/game/scene/gamedialog/versionUpdateGuide"
        local td = versionUpdateGuide:new()
        td:init(3,sceneGame,true)
    end
end

--获取版本更新信息并弹板
function G_getVersionMigrate(isEnforce)
    if G_curPlatName()=="0" or G_curPlatName()=="9002001" or G_curPlatName()=="9002002" or G_curPlatName()=="9002004" then
        if (base.versionMigrate == 1 and base.versionMigrateFlag ~= 2 and G_versionMigrateIsShow ~= true) or isEnforce==true then
            local isNewVersion
            if G_curPlatName()=="9002001" then
                isNewVersion = false
            elseif G_curPlatName()=="9002002" or G_curPlatName()=="9002004" then
                isNewVersion = true
            elseif G_curPlatName()=="0" then
                isNewVersion = false
            end
            
            
            local times = 0
            if isNewVersion == false and isEnforce ~= true then
                local zoneId=tostring(base.curZoneID)
                local gameUid=tostring(playerVoApi:getUid())
                local settingsKey = "vM@"..gameUid.."@"..zoneId
                local settingsValue = CCUserDefault:sharedUserDefault():getStringForKey(settingsKey)
                local ts = 0
                if settingsValue ~= "" then
                    local valueArr=Split(settingsValue,"_")
                    if valueArr[1] and valueArr[2] then
                        ts = tonumber(valueArr[1])
                        if ts ~= G_getWeeTs(base.serverTime) then
                            times = 0
                        else
                            times = tonumber(valueArr[2])
                        end
                    end
                end
            end
            --每日弹板的最大次数
            local maxTimes = 3
            
            if playerCfg.back then
                if playerCfg.back.numLimit then
                    maxTimes = playerCfg.back.numLimit
                end
            end

            
          
            if (isNewVersion == false and times < maxTimes) or (isNewVersion == true and base.versionMigrateFlag == 1) then
                G_versionMigrateIsShow = true
                require "luascript/script/componet/popDialog"
                
                popDialog:createVersionMigrate(sceneGame,35,isNewVersion,isEnforce)
                
                if isNewVersion == false and isEnforce ~= true then
                    times = times + 1
                    local zoneId=tostring(base.curZoneID)
                    local gameUid=tostring(playerVoApi:getUid())
                    local settingsKey = "vM@"..gameUid.."@"..zoneId
                    local newSettingsValue = G_getWeeTs(base.serverTime).."_"..times
                    CCUserDefault:sharedUserDefault():setStringForKey(settingsKey,newSettingsValue)
                    CCUserDefault:sharedUserDefault():flush()
                end
                return true
            end
        end
    end
    return false
end
--CPP从lua获取数据
function G_getDataFromLua(jsonParam)
    local param = G_Json.decode(jsonParam);
    local result="";

    print("action"..param["action"])

    if param["action"] == "getUserInfo" then
        result = G_getUserInfo();
    elseif param["action"] == "getLoginUrl" then
        local loginurl=G_getPlatFormLoginUrl()
        local logUrl=platCfg["platCfgLoginUrl"][G_curPlatName()]
        if logUrl~=nil then
            loginurl=loginurl..logUrl
        end
        result = loginurl;
    elseif param["action"] == "getServerTime" then
        result = base.serverTime
    elseif param["action"] == "getPayUrl" then
        result = G_getPlatFormPayUrl();
    elseif param["action"] == "getCreatePayOrderUrl" then
        result = G_getCreatePayOrderUrl();
    elseif param["action"] == "changeServer" then
        if G_curPlatName()=="9009002" and G_Version>=7 then
            G_showLoginLoading(10,false)
            PlatformManage:shared():showLogin()
        else
            base:changeServer()
        end
    elseif param["action"] == "BDPushBind" or param["action"] == "GCM" then
        print("推送开启成功! 数据: "..jsonParam)
        --[[
        如果action=BDPushBind
            "errorCode":errorCode
            "appid":appid
            "userId":userId
            "channelId":channelId
            其中errorCode为int，其他为string。errorCode为0表示成功。定点推送需要userId和 channelId
        ]]
        require "luascript/script/game/gamemodel/push/pushController"
        pushController:initSuccess(param)
    elseif param["action"] == "BDPushNoti" then
        print("")
        --[[
        如果action=BDPushNoti
            "title":title         ios此项为""
            "description":description
            "customContentString":customContentString
            所有参数为string，customContentString为json型字符串，键值由发送消息时填写的内容决定。
        ]]

    elseif param["action"] == "BDPushUnbind" then
        print("")
        --[[
        如果action=BDPushUnbind       IOS没有此action
            "errorCode":errorCode
            其中errorCode为int，其他为string。errorCode为0表示成功。
        ]]
    elseif param["action"] == "musicOn" then
        CCUserDefault:sharedUserDefault():setIntegerForKey("gameSettings_musicSetting", 100)
        CCUserDefault:sharedUserDefault():setIntegerForKey("gameSettings_effectSetting", 100)
        CCUserDefault:sharedUserDefault():flush()

    elseif param["action"] == "musicOff" then
        CCUserDefault:sharedUserDefault():setIntegerForKey("gameSettings_musicSetting", 0)
        CCUserDefault:sharedUserDefault():setIntegerForKey("gameSettings_effectSetting", 0)
        CCUserDefault:sharedUserDefault():flush()
    elseif param["action"] == "rebindCallBackSucess" then
        G_rebindCallBackSucess()
    elseif param["action"] == "rebindCallBackFail" then
        G_rebindCallBackFail()
    end
        
    return result;
end

function G_getUserInfo()
    local info = {};
    info["platformUserID"] = (base.platformUserId==nil and G_getTankUserName() or base.platformUserId);     --用户的平台ID
    info["gameUserID"] = tostring(playerVoApi:getUid());        --用户的游戏内部ID
    info["lv"] = tostring(playerVoApi:getPlayerLevel());        --用户等级
    info["exp"] = tostring(playerVoApi:getPlayerExp());         --用户经验
    info["userName"] = tostring(playerVoApi:getPlayerName());   --用户名字
    info["energy"] = tostring(playerVoApi:getEnergy());         --用户能量
    info["gold"] = tostring(playerVoApi:getGems());             --用户金币数量
    info["honors"] = tostring(playerVoApi:getHonors());         --用户声望
    info["rank"] = tostring(playerVoApi:getRank());             --用户军衔
    info["vipLevel"] = tostring(playerVoApi:getVipLevel());     --用户的VIP等级
    info["zoneID"] = tostring(base.curZoneID);                  --用户的服务器ID
    --东南亚特殊需求，服务器ID合服之后传原来的
    if (G_curPlatName()=="9008001" or G_curPlatName()=="9008002" or G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004" or G_curPlatName()=="9004032") or G_is3KwanPlat()==true then
        if(base.curOldZoneID and tonumber(base.curOldZoneID)>0 and base.curOldZoneID~=base.curZoneID)then
            info["zoneID"] = tostring(base.curOldZoneID);
        end
    end
    info["zoneName"]=tostring(base.curZoneServerName);          --用户的服务器名称
    info["inguide"]=tostring(newGuidMgr:isNewGuiding()==true and "1" or "0"); --是否新手引导
    info["backday"]=G_getBackDay()                              --用户回头
    info["isnew"]=tonumber((base.serverTime-tonumber(playerVoApi:getRegdate()))<=4 and 1 or 0);--是否是新注册的用户
    info["isPay"]=tostring(playerVoApi:getBuygems()>0 and 1 or 0)
    info["regdate"]=tostring(playerVoApi:getRegdate())
    info["ts"]=tostring(base.serverTime)

    local guild_id=""
    local gid=playerVoApi:getPlayerAid()
    if gid and gid~=0 then
        guild_id=gid
    end
    local guild_name=""
    local aName=playerVoApi:getPlayerAname()
    if aName then
        guild_name=aName
    end
    info["guild_name"]=tostring(guild_name)--玩家公会名称
    info["guild_id"]=tostring(guild_id)--玩家公会id
   -- info["fighting"]=tostring(playerVoApi:getPlayerPower())--玩家战斗力
    local power=playerVoApi:getPlayerPower()
    if tonumber(power) > 2147483647 then
        power=2147483647
    end
    info["fighting"]=tostring(power)--玩家战斗力


    local buildVo=buildingVoApi:getBuildiingVoByBId(1)
    local chapterLv_small=checkPointVoApi:getUnlockChapterNum()
    info["hasTeam"]=tostring((playerVoApi:getPlayerAid()==0 and "false" or "true"))--是否有公会
    info["buildLv"]=tostring(buildVo.level)--主建筑等级
    info["chapterLv"]=tostring(chapterLv_small)--关卡等级

    local infoJSON = G_Json.encode(info);
    return infoJSON;
end

--Android GooglePlaySuccess
function buyFromAndroidSuccess(data,signature,platform)
        deviceHelper:luaPrint("data:"..data)
        deviceHelper:luaPrint("signature:"..signature)

        local function callback(fn,data)
            deviceHelper:luaPrint("支付后台返回"..data)
            local sData=G_Json.decode(tostring(data))
        --    local success,Jdata=base:checkServerData(data)
        --    if success==true then
              --      if sData.error=="0" then
                        local purchaseToken=sData.token    -- Jdata.data.payment.token
                        AppStorePayment:shared():finishPayForAndroid(purchaseToken,"","","","")
              --      end
       --     end
        end
        
        local requestParmTB={}
        
        requestParmTB["data"]= data
        requestParmTB["signature"]= signature

        socketHelper:userPaymentForAndroid(requestParmTB,platform,callback)
        return
end



function G_returnToLoginScene(data)
    base:changeServer()
end

function loginFromAndroid()
    
end

function ShowNOSpeed()
    local tsD=smallDialog:new()
    tsD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisSpeed"),nil,4)

end
function ShowNOCancel()
    local tsD=smallDialog:new()
    tsD:initSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("indexisfinish"),nil,4)

end

function G_getGuid()
    local str=deviceHelper:guid()
    local str1=tostring(deviceHelper:getRandom())
    local str2=tostring(deviceHelper:getRandom())
    local str3=tostring(deviceHelper:getRandom())
    str=str..str1..str2..str3

    --return "QH_142899446"
    --return "62ACAE69-A21B-B6C9-7DF1-59D1B08CBAEF"
    return str
end

-- 供C++获取程序强制更新下载地址
function G_getUpdateUrl()
    return (serverCfg.updateurl==nil and "" or serverCfg.updateurl)
end

--平台登陆地址
function G_getPlatFormLoginUrl()
    if base.loginurl~=nil then
        return base.loginurl
    else
        return ""
    end
end

--平台登陆地址
function G_getPlatFormPayUrl()
    if base.payurl~=nil then
        return base.payurl
    else
        return ""
    end
end
--创建订单地址
function G_getCreatePayOrderUrl()
    if base.orderurl~=nil then
        return base.orderurl
    else
        return ""
    end
end



-- lua访问C++方法公共接口
function G_accessCPlusFunction(cjson)
    if PlatformManage~=nil and PlatformManage:shared().AccessCPlusFromLua~=nil then
        return PlatformManage:shared():AccessCPlusFromLua(cjson)
    end
end
-- C++ 访问lua 方法
function G_cPlusAccessFunction(cjson)
    local sData=G_Json.decode(tostring(cjson))
    if sData["action"]=="bindFacebookAccount" then
        local fbid=sData["fbid"]
        deviceHelper:luaPrint("fbid:"..fbid)
        if platCfg.platRayJoyAccountPrefix[G_curPlatName()]~=nil then
            fbid=platCfg.platRayJoyAccountPrefix[G_curPlatName()]["fb"]..fbid
        end
        G_bindUserACCount(fbid)
    elseif  sData["action"]=="getPayCallBackUrl"  then
        do
            return platCfg.platCfgCallbackurl[G_curPlatName()]
        end
    -- elseif  sData["action"]=="G_getAllOpenDialogName"  then
    --     G_getAllOpenDialogName()
    end
end

--获取到平台好友
function G_onGetPlatformFriend(dataJson)
    friendVoApi:onGetFriendFromFB(dataJson)
end

--获取到自己的平台信息
function G_onGetMyPlatformInfo(dataJson)
    local data
    if(dataJson==nil or dataJson=="")then
        data={}
    else
        data=G_Json.decode(dataJson)
    end
    playerVoApi:onGetPlatformInfo(data)
end
--存储服务器的配置字符串
function G_setServerCfg(str)
    CCUserDefault:sharedUserDefault():setStringForKey(G_local_svrcfg,str)
    CCUserDefault:sharedUserDefault():flush()
end

--获取存储服务器的配置字符串
function G_getServerCfg()
    return  CCUserDefault:sharedUserDefault():getStringForKey(G_local_svrcfg)
end


--存储服务器的配置字符串
function G_setServerCfgMix(str)
    CCUserDefault:sharedUserDefault():setStringForKey(G_local_svrcfgMix,str)
    CCUserDefault:sharedUserDefault():flush()
end

--获取存储服务器的配置字符串
function G_getServerCfgMix()
    return  CCUserDefault:sharedUserDefault():getStringForKey(G_local_svrcfgMix)
end

function G_initAllServer()
    G_sendGerEvent("e5")
    local istest = CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")
    if platCfg.platCfgGetServerListFromServer[G_curPlatName()]~=nil or istest==1 then  --需要从服务器获取配置的平台
        if G_getServerCfg()~="" then
            serverCfg.allserver=nil
            serverCfg.allserver={}
            serverCfg.allChatServer=nil
            serverCfg.allChatServer={}
            svrCfgData=G_getServerCfg()

            local convert1str={["qnmd001"]="http://",["dyd582"]="tank",["fpb$3bn"]=".com",["rt39me"]=".php",["qn3mlgb"]="raysns",["klasdty"]="1500",["tyuotu"]="300"} 

            for k,v in pairs(convert1str) do
                svrCfgData=string.gsub(svrCfgData,k,v)
            end

            deviceHelper:luaPrint("svrCfgData==========="..svrCfgData)
            svrCfgData=G_Json.decode(svrCfgData)
            local countrySvrTb=svrCfgData[1]
            for k,v in pairs(countrySvrTb) do
                local tmpCountryTb={}
                serverCfg.allserver[k]=tmpCountryTb
                for kk,vv in pairs(v) do  --vv 拼成的字符串
                     local oneSvrTb={} 
                      
                     local parmTb=Split(vv,",")
                     for pIndex=1,#parmTb,1 do
                            if pIndex==1 then
                                oneSvrTb["name"]=parmTb[pIndex]
                            elseif pIndex==2 then
                                oneSvrTb["userip"]=parmTb[pIndex]
                            elseif pIndex==3 then
                                oneSvrTb["ip"]=parmTb[pIndex]
                            elseif pIndex==4 then
                                oneSvrTb["port"]=parmTb[pIndex]
                            elseif pIndex==5 then
                                oneSvrTb["zoneid"]=parmTb[pIndex]
                            elseif pIndex==6 then
                                oneSvrTb["domain"]=parmTb[pIndex]
                            elseif pIndex==7 then
                                oneSvrTb["loginurl"]=parmTb[pIndex]
                            elseif pIndex==8 then
                                oneSvrTb["payurl"]=parmTb[pIndex]
                            elseif pIndex==9 then
                                oneSvrTb["orderurl"]=parmTb[pIndex]
                            elseif pIndex==10 then
                                oneSvrTb["isnew"]=parmTb[pIndex]
                            elseif pIndex==11 then
                                oneSvrTb["oldzoneid"]=parmTb[pIndex]
                            end
                      end
                      table.insert(tmpCountryTb,oneSvrTb)
                end
            end
            
            local chatSvrTb=svrCfgData[2]
            for k,v in pairs(chatSvrTb) do
                local tmpChatTb={}
                serverCfg.allChatServer[k]=tmpChatTb
                
                for kk,vv in pairs(v) do  --vv 拼成的字符串
                     local oneSvrTb={}   
                     local parmTb=Split(vv,",")
                     for pIndex=1,#parmTb,1 do
                            if pIndex==1 then
                                oneSvrTb["name"]=parmTb[pIndex]
                            elseif pIndex==2 then
                                oneSvrTb["ip"]=parmTb[pIndex]
                            elseif pIndex==3 then
                                oneSvrTb["port"]=parmTb[pIndex]
                            end
                      end
                      table.insert(tmpChatTb,oneSvrTb)
                end
            end
        end

        if G_getServerCfgMix()~="" then
            serverCfg.mixAllServer={}
            svrCfgData=G_getServerCfgMix()

            local convert1str={["qnmd001"]="http://",["dyd582"]="tank",["fpb$3bn"]=".com",["rt39me"]=".php",["qn3mlgb"]="raysns",["klasdty"]="1500",["tyuotu"]="300"}

            for k,v in pairs(convert1str) do
                svrCfgData=string.gsub(svrCfgData,k,v)
            end

            svrCfgData=G_Json.decode(svrCfgData)
            local countrySvrTb=svrCfgData[1]
            for k,v in pairs(countrySvrTb) do
                local tmpCountryTb={}
                serverCfg.mixAllServer[k]=tmpCountryTb
                for kk,vv in pairs(v) do  --vv 拼成的字符串
                     local oneSvrTb={} 
                      
                     local parmTb=Split(vv,",")
                     for pIndex=1,#parmTb,1 do
                            if pIndex==1 then
                                oneSvrTb["name"]=parmTb[pIndex]
                            elseif pIndex==2 then
                                oneSvrTb["userip"]=parmTb[pIndex]
                            elseif pIndex==3 then
                                oneSvrTb["ip"]=parmTb[pIndex]
                            elseif pIndex==4 then
                                oneSvrTb["port"]=parmTb[pIndex]
                            elseif pIndex==5 then
                                oneSvrTb["zoneid"]=parmTb[pIndex]
                            elseif pIndex==6 then
                                oneSvrTb["domain"]=parmTb[pIndex]
                            elseif pIndex==7 then
                                oneSvrTb["loginurl"]=parmTb[pIndex]
                            elseif pIndex==8 then
                                oneSvrTb["payurl"]=parmTb[pIndex]
                            elseif pIndex==9 then
                                oneSvrTb["orderurl"]=parmTb[pIndex]
                            elseif pIndex==10 then
                                oneSvrTb["isnew"]=parmTb[pIndex]
                            elseif pIndex==11 then
                                oneSvrTb["oldzoneid"]=parmTb[pIndex]
                            end
                      end
                      table.insert(tmpCountryTb,oneSvrTb)
                end
            end
        else
            G_getServerCfgFromHttpForMix(true)
        end
    end
end


function G_getServerCfgFromHttp(getall)
    G_getServerCfgFromHttpForMix(getall)
    local istest = CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")
    if platCfg.platCfgGetServerListFromServer[G_curPlatName()]~=nil or istest==1 then  --需要从服务器获取配置的平台
        if getall==false or base.getSvrConfigFromHttpSuccess==false then --本地没有存放数据，需要获取推荐服务器
             if istest==1 then
                if string.find(serverCfg.svrCfgUrl,"getconfig_test")==nil then
                   serverCfg.svrCfgUrl=G_stringGsub(serverCfg.svrCfgUrl,"getconfig","getconfig_test")
                end
             end
             local svrCfgData=""
             local tmpTb={}
                tmpTb["action"]="getChannel"
                tmpTb["parms"]={}

                local cjson=G_Json.encode(tmpTb)

             local tmpChannedId=G_accessCPlusFunction(cjson)
             if getall==false then
                svrCfgData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(serverCfg.svrCfgUrl).."?country="..G_country.."&plat="..G_curPlatName().."&pkg="..G_Version.."&chid="..tmpChannedId,"")
                -- svrCfgData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(serverCfg.svrCfgUrl).."?country="..G_country.."&plat=".."9002002".."&pkg="..G_Version.."&chid="..tmpChannedId,"")
             else
                svrCfgData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(serverCfg.svrCfgUrl).."?plat="..G_curPlatName().."&pkg="..G_Version.."&chid="..tmpChannedId,"")
                -- svrCfgData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(serverCfg.svrCfgUrl).."?plat=".."9002002".."&pkg="..G_Version.."&chid="..tmpChannedId,"")
                if svrCfgData~="" then
                     base.getSvrConfigFromHttpSuccess=true
                end
             end
             if svrCfgData=="" then
                  do
                      return false
                  end
             end
             serverCfg.allserver=nil
             serverCfg.allserver={}
             serverCfg.allChatServer=nil
             serverCfg.allChatServer={}
             G_setServerCfg(svrCfgData)
        end
        if G_getServerCfg()~="" then
            serverCfg.allserver=nil
            serverCfg.allserver={}
            serverCfg.allChatServer=nil
            serverCfg.allChatServer={}
            svrCfgData=G_getServerCfg()

            local convert1str={["qnmd001"]="http://",["dyd582"]="tank",["fpb$3bn"]=".com",["rt39me"]=".php",["qn3mlgb"]="raysns",["klasdty"]="1500",["tyuotu"]="300"}

            for k,v in pairs(convert1str) do
                svrCfgData=string.gsub(svrCfgData,k,v)
            end

            svrCfgData=G_Json.decode(svrCfgData)
            local countrySvrTb=svrCfgData[1]

            for k,v in pairs(countrySvrTb) do
                local tmpCountryTb={}
                serverCfg.allserver[k]=tmpCountryTb
                for kk,vv in pairs(v) do  --vv 拼成的字符串
                     local oneSvrTb={} 
                      
                     local parmTb=Split(vv,",")
                     for pIndex=1,#parmTb,1 do
                            if pIndex==1 then
                                oneSvrTb["name"]=parmTb[pIndex]
                            elseif pIndex==2 then
                                oneSvrTb["userip"]=parmTb[pIndex]
                            elseif pIndex==3 then
                                oneSvrTb["ip"]=parmTb[pIndex]
                            elseif pIndex==4 then
                                oneSvrTb["port"]=parmTb[pIndex]
                            elseif pIndex==5 then
                                oneSvrTb["zoneid"]=parmTb[pIndex]
                            elseif pIndex==6 then
                                oneSvrTb["domain"]=parmTb[pIndex]
                            elseif pIndex==7 then
                                oneSvrTb["loginurl"]=parmTb[pIndex]
                            elseif pIndex==8 then
                                oneSvrTb["payurl"]=parmTb[pIndex]
                            elseif pIndex==9 then
                                oneSvrTb["orderurl"]=parmTb[pIndex]
                            elseif pIndex==10 then
                                oneSvrTb["isnew"]=parmTb[pIndex]
                            elseif pIndex==11 then
                                oneSvrTb["oldzoneid"]=parmTb[pIndex]
                            end
                      end
                      local isValidServer=true
                      if platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]~=nil then
                            local oldzoneid = tonumber(oneSvrTb["oldzoneid"])
                            if oldzoneid and oldzoneid > 0 and oldzoneid ~= tonumber(oneSvrTb[zoneid]) then
                                if oldzoneid < tonumber(platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]) or (oldzoneid>500 and oldzoneid<700)then
                                    isValidServer = false
                                end
                            elseif tonumber(oneSvrTb["zoneid"])<tonumber(platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]) or (tonumber(oneSvrTb["zoneid"])>500 and tonumber(oneSvrTb["zoneid"])<700 )then
                                isValidServer=false
                            end
                      end
                      if isValidServer==true then
                         table.insert(tmpCountryTb,oneSvrTb)
                      end
                end
            end
            
            local chatSvrTb=svrCfgData[2]
            for k,v in pairs(chatSvrTb) do
                local tmpChatTb={}
                serverCfg.allChatServer[k]=tmpChatTb
                
                for kk,vv in pairs(v) do  --vv 拼成的字符串
                     local oneSvrTb={}   
                     local parmTb=Split(vv,",")
                     for pIndex=1,#parmTb,1 do
                            if pIndex==1 then
                                oneSvrTb["name"]=parmTb[pIndex]
                            elseif pIndex==2 then
                                oneSvrTb["ip"]=parmTb[pIndex]
                            elseif pIndex==3 then
                                oneSvrTb["port"]=parmTb[pIndex]
                            end
                      end
                      table.insert(tmpChatTb,oneSvrTb)
                end
            end
            if svrCfgData[3]~=nil and svrCfgData[3]~="" then
                 base.gflogUrl=svrCfgData[3]
                 CCUserDefault:sharedUserDefault():setStringForKey("tank_gunfulog",base.gflogUrl)
                 CCUserDefault:sharedUserDefault():flush()

            end
            if svrCfgData[4]~=nil and svrCfgData[4]~="" then
                 base.kfzUrl=svrCfgData[4]
                 CCUserDefault:sharedUserDefault():setStringForKey("tank_kfz_url",base.kfzUrl)
                 CCUserDefault:sharedUserDefault():flush()

            end
        end
    end
    return true
end

--获取混服服务器列表
function G_getServerCfgFromHttpForMix(getall)
    local mixSvrCfgUrl
    if (G_curPlatName()=="9002002") and tonumber(base.curZoneID) >= 211 then -- 3k ios 211服以上属于混服
        mixSvrCfgUrl = "http://bigship-3k-in.raygame1.com/tankheroclient/getconfig.php"
    elseif (G_curPlatName()=="9001001" or G_curPlatName()=="9001007") then  -- 3kwan显示601~727服，需要请求3kios的开服列表
        mixSvrCfgUrl = "http://bigship-3kios-in.raygame1.com/tankheroclient/getconfig.php"
    end
    if mixSvrCfgUrl == nil then
        do return false end
    end

    local istest = CCUserDefault:sharedUserDefault():getIntegerForKey("test_turntest")
    if platCfg.platCfgGetServerListFromServer[G_curPlatName()]~=nil or istest==1 then  --需要从服务器获取配置的平台
        if getall==false or base.getSvrConfigFromHttpForMixSuccess==false then --本地没有存放数据，需要获取推荐服务器
             if istest==1 then
                if string.find(mixSvrCfgUrl,"getconfig_test")==nil then
                   mixSvrCfgUrl=G_stringGsub(mixSvrCfgUrl,"getconfig","getconfig_test")
                end
             end
             local svrCfgData=""
             local tmpTb={}
             tmpTb["action"]="getChannel"
             tmpTb["parms"]={}

             local cjson=G_Json.encode(tmpTb)

             local tmpChannedId=G_accessCPlusFunction(cjson)
             if getall==false then
                svrCfgData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(mixSvrCfgUrl).."?country="..G_country.."&plat="..G_curPlatName().."&pkg="..G_Version.."&chid="..tmpChannedId,"")
             else
                svrCfgData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(mixSvrCfgUrl).."?plat="..G_curPlatName().."&pkg="..G_Version.."&chid="..tmpChannedId,"")
                if svrCfgData~="" then
                     base.getSvrConfigFromHttpForMixSuccess=true
                end
             end
             if svrCfgData=="" then
                  do
                      return false
                  end
             end
             serverCfg.mixAllServer={}
             G_setServerCfgMix(svrCfgData)
        end
        if G_getServerCfgMix()~="" then
            serverCfg.mixAllServer={}
            local svrCfgData=G_getServerCfgMix()

            local convert1str={["qnmd001"]="http://",["dyd582"]="tank",["fpb$3bn"]=".com",["rt39me"]=".php",["qn3mlgb"]="raysns",["klasdty"]="1500",["tyuotu"]="300"} 

            for k,v in pairs(convert1str) do
                svrCfgData=string.gsub(svrCfgData,k,v)
            end

            svrCfgData=G_Json.decode(svrCfgData)
            local countrySvrTb=svrCfgData[1]

            for k,v in pairs(countrySvrTb) do
                local tmpCountryTb={}
                serverCfg.mixAllServer[k]=tmpCountryTb
                for kk,vv in pairs(v) do  --vv 拼成的字符串
                     local oneSvrTb={} 
                      
                     local parmTb=Split(vv,",")
                     for pIndex=1,#parmTb,1 do
                            if pIndex==1 then
                                oneSvrTb["name"]=parmTb[pIndex]
                            elseif pIndex==2 then
                                oneSvrTb["userip"]=parmTb[pIndex]
                            elseif pIndex==3 then
                                oneSvrTb["ip"]=parmTb[pIndex]
                            elseif pIndex==4 then
                                oneSvrTb["port"]=parmTb[pIndex]
                            elseif pIndex==5 then
                                oneSvrTb["zoneid"]=parmTb[pIndex]
                            elseif pIndex==6 then
                                oneSvrTb["domain"]=parmTb[pIndex]
                            elseif pIndex==7 then
                                oneSvrTb["loginurl"]=parmTb[pIndex]
                            elseif pIndex==8 then
                                oneSvrTb["payurl"]=parmTb[pIndex]
                            elseif pIndex==9 then
                                oneSvrTb["orderurl"]=parmTb[pIndex]
                            elseif pIndex==10 then
                                oneSvrTb["isnew"]=parmTb[pIndex]
                            elseif pIndex==11 then
                                oneSvrTb["oldzoneid"]=parmTb[pIndex]
                            end
                      end
                      local isValidServer=true
                      if platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]~=nil then
                            local oldzoneid = tonumber(oneSvrTb["oldzoneid"])
                            if oldzoneid and oldzoneid > 0 and oldzoneid ~= tonumber(oneSvrTb[zoneid]) then
                                if oldzoneid < tonumber(platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]) or (oldzoneid>500 and oldzoneid<700)then
                                    isValidServer = false
                                end
                            elseif tonumber(oneSvrTb["zoneid"])<tonumber(platCfg.platCfgSetStartServerAsFirst[G_curPlatName()]) or (tonumber(oneSvrTb["zoneid"])>500 and tonumber(oneSvrTb["zoneid"])<700 )then
                                isValidServer=false
                            end
                      end
                      if isValidServer==true then
                         table.insert(tmpCountryTb,oneSvrTb)
                      end
                end
            end
        end
    end
    return true
end

function G_getCurChoseLanguage()
    if G_language=="" then
        G_language=CCUserDefault:sharedUserDefault():getStringForKey(G_local_curLanguage)
    end
    return G_language
end

--全局函数 游戏拿到语言后需要先判定是否为法语，如果是法语，需要修改"LV." 这个变量
function G_LV()
    if G_getCurChoseLanguage()=="fr" then
        if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
            return " Niv."
        end
        return G_FLV
    else
        return G_ELV
    end
end


function G_bindUserACCount(pid)
    deviceHelper:luaPrint("G_bindUserACCount....."..pid)
         if pid==nil then
            pid=base.platformUserId
         end
    ------以下调用http绑定账号
        local ret,retTb
        if pid~=base.platformUserId then
                local cuname=G_getTankUserName()
                local cuid=playerVoApi:getUid()
                local zid=tostring(base.curZoneID)
                if base.curOldZoneID~=nil and base.curOldZoneID~=0 and base.curOldZoneID~="0" and base.curOldZoneID~="" then
                    zid=tostring(base.curOldZoneID)
                end
                local curlStr=serverCfg.baseUrl..serverCfg.serverBindCountUrl.."?uid="..cuid.."&username="..pid.."&password=123456".."&oldpassword="..G_getTankUserPassWord().."&oldusername="..cuname.."&zoneid="..zid

               deviceHelper:luaPrint("curlStr:"..curlStr)

                local retData=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(curlStr),"")
                if retData=="" then
                    do
                        return
                    end
                end
                ret,retTb=base:checkServerData(retData,false)
        end
        if ret==nil then
            ret=true
            retTb={["ret"]=0}
        end
        if ret==true then
                 
              print("http绑定请求成功")
              local result=retTb.ret
                    if result==0 then
                        G_loginAccountType=1
                        G_setLocalTankUserName(pid)
                        G_setLocalTankPwd("123456")
                          if G_loginType==2 then
                                base.loginAccountType=0
                          end
                         
                        CCUserDefault:sharedUserDefault():setStringForKey("rayjoyAccountLastLoginType",0)--记录最后一次登录的账号类型
                        CCUserDefault:sharedUserDefault():flush()

                        
                        G_setTankIsguest("0")
                        playerVoApi:setIsGuest("0")
                        local function bindCallBack(fn,sdata)
                            base:checkServerData(sdata) 
                            if G_curPlatName()=="5" or G_curPlatName()=="9" or G_curPlatName()=="45" then
                                    CCUserDefault:sharedUserDefault():setStringForKey("isBindFL","1");
                                    CCUserDefault:sharedUserDefault():flush();

                            end
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("congratulation")..getlocal("bindSuccess",{getlocal("facebook")}),nil,5)
                        end
                        socketHelper:bindingAccount(bindCallBack)
                        
                    end

        else --发生错误
              if G_loginType==1 then --第三方账号
                  if G_curPlatName()=="0" or G_curPlatName()=="9005001" or curPlatName()=="9005002" or curPlatName()=="9005047" then
                      FBSdkHelper:exitLogin() --facebook
                  end
              elseif G_curPlatName()=="9006001" then
                PlatformManage:shared():loginOut()
              end
              do
                 return
              end
        end
------以上调用http获取uid和token
end

--根据时间戳获取当前服务器的日期，用的还是os.date，但是根据时区偏差做了修正




function G_checkEmjoy(str)
    if platCfg.platCfgCheckEmoji[G_curPlatName()]~=nil then
            local retstr=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(serverCfg.checkEmojiUrl).."?text="..str,"")
            if tonumber(retstr)==0 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("checkEmjoy"),true,20)

                do
                    return false
                end
            end
    end
    
    return true
end
function G_onSendAppRequest(jsonParam)
    friendVoApi:onSendAppRequest(jsonParam);
end
function G_getInviteFriendReward(jsonParam)
    friendVoApi:getInviteFriendReward(jsonParam);
end

--保留几位小数
function G_keepNumber(number,digital)
    if number then
        if digital==nil then
            digital=2
        end
        local intNum,decNum=math.modf(tonumber(number))
        decNum=string.format("%0."..digital.."f",decNum)
        local num=tonumber(intNum)+tonumber(decNum)
        return num
    end
    return number
end

--滚动动画显示文本 --infeedOrVertical 1 横向或是2 竖向滚动，isLoop 是否循环滚动
function G_LabelRollView(size,content,textSize,kCCTextAlignment,color,setAnchorY,content2,color2,stayTime,rollTime,infeedOrVertical,isLoop)
 local cellHeight
    local descLb,descLb2
    local posUp,posDown
    local change
    if kCCTextAlignment==nil then
        kCCTextAlignment=kCCTextAlignmentCenter
    end
    local function eventHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize
            if cellHeight==nil then
                local descLb2=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                cellHeight=descLb2:getContentSize().height
            end
            tmpSize=CCSizeMake(size.width,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local showLayer = CCLayer:create()
            showLayer:setPosition(ccp(0,0))
            showLayer:setContentSize(CCSizeMake(size.width,size.height))
            cell:addChild(showLayer)
            if cellHeight==nil then
                local descLb1=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                cellHeight=descLb1:getContentSize().height
            end

            local posX=size.width/2
            local posY=size.height/2
            local anchorX=0.5
            local anchorY=0.5
            if setAnchorY then
                anchorY = setAnchorY
            end
            local kCCVerticalTextAlignment=kCCVerticalTextAlignmentCenter
            if cellHeight<size.height then
                cellHeight=size.height
            elseif cellHeight>size.height then
                anchorY=1
                posY=cellHeight-5
                kCCVerticalTextAlignment=kCCVerticalTextAlignmentTop
            end
            descLb=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignment)
            if kCCTextAlignment==kCCTextAlignmentCenter then
                anchorX=0.5
                posX=size.width/2
            elseif kCCTextAlignment==kCCTextAlignmentLeft then
                anchorX=0
                posX=0
            elseif kCCTextAlignment==kCCTextAlignmentRight then
                anchorX=1
                posX=size.width
            end
            descLb:setAnchorPoint(ccp(anchorX,anchorY))
            descLb:setPosition(ccp(posX,posY))
            showLayer:addChild(descLb,2)
            if color then
                descLb:setColor(color)
            end

            if content2 then
                descLb2 =GetTTFLabelWrap(content2,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignment)
                descLb2:setAnchorPoint(ccp(anchorX,anchorY))
                showLayer:addChild(descLb2,2)
                if color2 then
                    descLb2:setColor(color2)
                end
            end
            local moveBy,setOrigin
            if infeedOrVertical ==1 then --拿到横竖滚动前后的坐标位置
                posUp =posX-size.width
                posDown = posX+size.width*0.5
                descLb2:setPosition(ccp(posUp,posY))
                moveBy =CCMoveBy:create(rollTime,ccp(posDown,posY))
                setOrigin =ccp(posUp,size.height)
            elseif infeedOrVertical ==2 then
                posUp =posY-size.height
                posDown =posY+size.height*0.5
                descLb2:setPosition(ccp(posX,posUp))
                moveBy =CCMoveBy:create(rollTime,ccp(posX,posDown))
                setOrigin =ccp(size.width,posUp)
            end

            local function callgo(idx)

                if infeedOrVertical ==1 then 
                    posUp =posUp-size.width*2
                    setOrigin =ccp(posUp,posY)
                elseif infeedOrVertical ==2 then
                    posUp =posUp-size.height
                    setOrigin =ccp(posX,posUp)
                end
                if idx ==1 then
                    descLb:setPosition(setOrigin)
                elseif idx ==2 then
                    descLb2:setPosition(setOrigin)
                end
            end 
            change=1
            local function callFirst(... )
                
                callgo(change)
                if change ==1 then
                    change=2
                else
                    change=1
                end
            end 
            local callFunc1 = CCCallFunc:create(callFirst)
            local delayTime = CCDelayTime:create(stayTime)
            local delayTime2 =CCDelayTime:create(stayTime+1)
            local acArr=CCArray:create()
            acArr:addObject(delayTime)
            acArr:addObject(moveBy)
            local spawn=CCSpawn:create(acArr)
            local acArr2=CCArray:create()
            acArr2:addObject(delayTime2)
            acArr2:addObject(callFunc1)
            local spawn2=CCSpawn:create(acArr2)
            local seq=CCSequence:createWithTwoActions(spawn,spawn2)
            showLayer:runAction(CCRepeatForever:create(seq))
            return cell
        elseif fn=="ccTouchBegan" then
            -- self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            -- self.isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end

    local function callBack(...)
        return eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,size,nil)
    return tv,descLb
end
--一个文本的tableview
function G_LabelTableView(size,content,textSize,kCCTextAlignment,color,setAnchorY,verticalTextAlignment)
    local cellHeight
    local descLb
    if kCCTextAlignment==nil then
        kCCTextAlignment=kCCTextAlignmentCenter
    end
    local function eventHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize
            if cellHeight==nil then
                if content and type(content)=="table" then
                    cellHeight=0
                    for k,v in pairs(content) do
                        local descLb2=GetTTFLabelWrap(v,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                        cellHeight=cellHeight+descLb2:getContentSize().height+5
                    end
                    cellHeight=cellHeight+30
                else
                    local descLb2=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                    cellHeight=descLb2:getContentSize().height+30
                end
            end
            tmpSize=CCSizeMake(size.width,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local posYTab={}
            local heiTab={}
            if cellHeight==nil then
                if content and type(content)=="table" then
                    cellHeight=0
                    for k,v in pairs(content) do
                        local descLb1=GetTTFLabelWrap(v,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                        cellHeight=cellHeight+descLb1:getContentSize().height+5
                    end
                    cellHeight=cellHeight+30
                else
                    local descLb1=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                    cellHeight=descLb1:getContentSize().height+30
                end
            end
            if content and type(content)=="table" then
                for k,v in pairs(content) do
                    local tempLb=GetTTFLabelWrap(v,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
                    table.insert(heiTab,tempLb:getContentSize().height)
                end
            end

            local posX=size.width/2
            local posY=size.height/2
            local anchorX=0.5
            local anchorY=0.5
            local kCCVerticalTextAlignment=kCCVerticalTextAlignmentCenter
            if cellHeight<size.height then
                if heiTab and SizeOfTable(heiTab)>0 then
                    local py
                    for k,v in pairs(heiTab) do
                        if py==nil then
                            py=size.height/2+(cellHeight-30-5)/2-v/2
                        else
                            py=py-v/2-5
                        end
                        table.insert(posYTab,py)
                        py=py-v/2
                    end
                end
                cellHeight=size.height
            elseif cellHeight>size.height then
                anchorY=1
                posY=cellHeight-5
                kCCVerticalTextAlignment=kCCVerticalTextAlignmentTop
                if heiTab and SizeOfTable(heiTab)>0 then
                    local py
                    for k,v in pairs(heiTab) do
                        if py==nil then
                            py=posY
                        else
                            -- py=py-v-5
                        end
                        table.insert(posYTab,py)
                        py=py-v-5
                    end
                end
            end
            if verticalTextAlignment then
                kCCVerticalTextAlignment = verticalTextAlignment
            end
            if kCCTextAlignment==kCCTextAlignmentCenter then
                anchorX=0.5
                posX=size.width/2
            elseif kCCTextAlignment==kCCTextAlignmentLeft then
                anchorX=0
                posX=0
            elseif kCCTextAlignment==kCCTextAlignmentRight then
                anchorX=1
                posX=size.width
            end
            if content and type(content)=="table" then
                for k,v in pairs(content) do
                    local descLb3=GetTTFLabelWrap(v,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignment)
                    descLb3:setAnchorPoint(ccp(anchorX,anchorY))
                    if posYTab and posYTab[k] then
                        posY=posYTab[k]
                    end
                    descLb3:setPosition(ccp(posX,posY))
                    cell:addChild(descLb3,2)
                    if color then
                        if type(color)=="table" and color[k] then
                            descLb3:setColor(color[k])
                        else
                            descLb3:setColor(color)
                        end
                    end
                end
            else
                if kCCVerticalTextAlignment == kCCVerticalTextAlignmentTop then
                    anchorY = 1
                    posY = cellHeight
                end
                descLb=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignment)
                descLb:setAnchorPoint(ccp(anchorX,anchorY))
                descLb:setPosition(ccp(posX,posY))
                cell:addChild(descLb,2)
                if color then
                    descLb:setColor(color)
                end
            end

            -- if cellHeight==nil then
            --     local descLb1=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignmentCenter)
            --     cellHeight=descLb1:getContentSize().height+30
            -- end

            -- local posX=size.width/2
            -- local posY=size.height/2
            -- local anchorX=0.5
            -- local anchorY=0.5
            -- if setAnchorY then
            --     anchorY = setAnchorY
            -- end
            -- local kCCVerticalTextAlignment=kCCVerticalTextAlignmentCenter
            -- if cellHeight<size.height then
            --     cellHeight=size.height
            -- elseif cellHeight>size.height then
            --     anchorY=1
            --     posY=cellHeight-5
            --     kCCVerticalTextAlignment=kCCVerticalTextAlignmentTop
            -- end
            -- descLb=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignment,kCCVerticalTextAlignment)
            -- if kCCTextAlignment==kCCTextAlignmentCenter then
            --     anchorX=0.5
            --     posX=size.width/2
            -- elseif kCCTextAlignment==kCCTextAlignmentLeft then
            --     anchorX=0
            --     posX=0
            -- elseif kCCTextAlignment==kCCTextAlignmentRight then
            --     anchorX=1
            --     posX=size.width
            -- end
            -- descLb:setAnchorPoint(ccp(anchorX,anchorY))
            -- descLb:setPosition(ccp(posX,posY))
            -- cell:addChild(descLb,2)
            -- if color then
            --     descLb:setColor(color)
            -- end

            return cell
        elseif fn=="ccTouchBegan" then
            -- self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            -- self.isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end

    local function callBack(...)
        return eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,size,nil)
    return tv,descLb
end

function G_updateSelectTankLayer(type,layer,layerNum,isShowTank,tankTb,heroTb,equipId,planePos,sequipSkill,aitroops,airShipId,mechaId)
    if G_editLayer[type]~=nil then
        G_editLayer[type]:updateSelect(type,layer,layerNum,isShowTank,tankTb,heroTb,equipId,planePos,sequipSkill,aitroops,airShipId,mechaId)
        do return end
    end

    for i=1,6,1 do
        local spA=layer:getChildByTag(i):getChildByTag(2)
        if spA~=nil then
            spA:removeFromParentAndCleanup(true)
        end
        local spB=layer:getChildByTag(i*10):getChildByTag(2)
        if spB~=nil then
            spB:removeFromParentAndCleanup(true)
        end

    end
    local tankTab=tankVoApi:getTanksTbByType(type)
    if tankTb then
        tankTab=tankTb
    end
    for k,v in pairs(tankTab) do

        local heroSp=layer:getChildByTag(k*10)
        local tankLb=tolua.cast(heroSp:getChildByTag(100+k),"CCLabelTTF")
        if tankLb then
            tankLb:setString(getlocal("fight_content_null"))
        end

        local sp=layer:getChildByTag(k)
        if v[1]~=nil and v[2]~=nil then
            G_addTouchSp(type,sp,v[1],v[2],layerNum,layer,isShowTank)
            
            if tankLb then
                local id=v[1]
                local num=v[2]
                local tId=(tonumber(id) or tonumber(RemoveFirstChar(id)))
                local tankStr=getlocal("item_type_number",{getlocal(tankCfg[tId].name),num})
                tankStr=G_getPointStr(tankStr,heroSp:getContentSize().width*0.9,20)
                tankLb:setString(tankStr)
            end
        end
    end 
    if type==7 or type==8 or type==9 or type==13 or type==14 or type==15 or type==17 or type==18 or type==21 or type==22 or type==23 or (type>=24 and type<=29) or (type>=31 and type<=32) or (type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4) or heroTb then
        local heroTab
        if heroTb then
            heroTab=heroTb
        elseif type==7 or type==8 or type==9 then
            heroTab=heroVoApi:getServerWarHeroList(type-6)
        elseif type==13 or type==14 or type==15 then
            heroTab=heroVoApi:getWorldWarHeroList(type-12)
        elseif type==17 or type==18 then
            heroTab=heroVoApi:getLocalWarHeroList()
        elseif type==21 or type==22 or type==23 then
            heroTab=heroVoApi:getPlatWarHeroList(type-20)
        elseif type==24 or type==25 or type==26 then
            heroTab=heroVoApi:getServerWarLocalHeroList(type-23)
        elseif type==27 or type==28 or type==29 then
            heroTab=heroVoApi:getServerWarLocalCurHeroList(type-26)
        elseif type==32 or type==31 then
            heroTab=heroVoApi:getAllianceWar2HeroList()
        elseif type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4 then
            heroTab=heroVoApi:getDefenceEnemyHeroList(type - G_troopType_defenceEnemy_troop1 + 1)
        end
        heroVoApi:setTroopsByTb(heroTab)
        for k,v in pairs(heroTab) do
            local tankSp=layer:getChildByTag(k)
            local heroLb=tolua.cast(tankSp:getChildByTag(100+k),"CCLabelTTF")
            if heroLb then
                heroLb:setString(getlocal("fight_content_null"))
            end
            local star=5
            for i=1,star do
                local starSize=15
                local starSpace=starSize
                local starSp=tolua.cast(tankSp:getChildByTag(200+i),"CCSprite")
                if starSp then
                    starSp:setVisible(false)
                end
            end

            local sp=layer:getChildByTag(k*10)
            local hid=v
            if hid and hid~=0 then
                local hero=heroVoApi:getHeroByHid(hid)
                if hero then
                    G_addHeroTouchSp(type,sp,hid,hero.productOrder,layerNum,layer,isShowTank)
                
                    if heroLb then
                        local heroName=""
                        if heroListCfg[hero.hid] then
                            heroName=getlocal(heroListCfg[hero.hid].heroName)
                        end
                        local level=hero.level or 1
                        if heroName and heroName~="" then
                            local heroStr="Lv."..level.." "..heroName
                            heroStr=G_getPointStr(heroStr,tankSp:getContentSize().width*0.9,20)
                            heroLb:setString(heroStr)
                        end 
                    end

                    local productOrder=hero.productOrder or 1
                    local star=productOrder
                    for i=1,star do
                        local starSize=15
                        local starSpace=starSize
                        local starSp=tolua.cast(tankSp:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            local px=tankSp:getContentSize().width/2-starSpace/2*(star-1)+starSpace*(i-1)
                            local py=tankSp:getContentSize().height+28+starSize/2
                            starSp:setPosition(ccp(px,py))
                            starSp:setVisible(true)
                        end
                    end
                end
            end
        end 
    end

    if isShowTank==1 then

    else
        for k=1,6 do
            local sp=layer:getChildByTag(k)
            local star=5
            for i=1,star do
                local starSize=15
                local starSpace=starSize
                local starSp=tolua.cast(sp:getChildByTag(200+i),"CCSprite")
                if starSp then
                    starSp:setVisible(false)
                end
            end
        end
    end

end

--打开竞技场面板
function G_openArenaDialog(layerNum,taskDialog)
    if base.ifMilitaryOpen==0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_noOpen"),30)
        do
            return
        end
    end
    local limitLv=10
    if playerVoApi:getPlayerLevel()<limitLv then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_limit",{limitLv}),30)
        do
            return
        end
    end
    if taskDialog then
        taskDialog:close()
    end
    if base.ma==1 then
        arenaVoApi:showShamBattleDialog(layerNum+1)
    else
        require "luascript/script/game/scene/gamedialog/arenaDialog/arenaDialog"
        local td=arenaDialog:new()
        local tbArr={getlocal("alliance_challenge_fight"),getlocal("fleetCard"),getlocal("mainRank")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("arena_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
end


--抽将领时展示英雄动画
--type：1.将领，2.魂魄，3.物品 4.装备研究所
--item：type为1和2是将领数据，type为3是物品数据
--heroIsExist：抽出的英雄是否已经存在
--addStr 额外增加的奖励的描述（目前是为审核版本做的更改）
function G_recruitShowHero(type,item,layerNum,heroIsExist,addSoulNum,callback,addStr)
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)

    local function callback()
     
    end
    local sceneSp=LuaCCSprite:createWithFileName("scene/lodingxin.jpg",callback)--G_StoryCheckPointBg
    
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum)*20-1)
    layer:addChild(sceneSp)
    sceneSp:setColor(ccc3(80, 80, 80))
    -- if G_isIphone5()==true then
    --     sceneSp:setScaleY(1.2)
    -- end



    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/1.plist")
        particleS:setScale(1)
        particleS.positionType=kCCPositionTypeFree
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        layer:addChild(particleS,10)
    end
    local function callback2()
        local mIcon
        if item.type=="h" then
            if item.eType=="h" then
                mIcon=heroVoApi:getHeroIcon(item.key,item.num)
            else
                mIcon=heroVoApi:getHeroIcon(item.key,1,false)
            end
        else
            mIcon=G_getItemIcon(item,100,false,layerNum)
        end
        if mIcon then
            local function callback3()
                local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                -- local lightSp = CCSprite:createWithSpriteFrameName("BgSelect.png")
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setPosition(ccp(320+7,G_VisibleSizeHeight/2+100))
                layer:addChild(lightSp,10)
                lightSp:setScale(2)

                local descStr=""
                local nameStr=item.name or ""
                if item.type=="h" and item.eType=="h" then
                else
                    nameStr=nameStr.."x"..item.num
                end
                if type==1 then
                    descStr=getlocal("getNewHeroDesc")
                elseif type==2 then
                    descStr=getlocal("getNewSoulDesc")
                elseif type==4 then
                    local propKey = heroEquipAwakeShopCfg.buyitem
                    local name,pic,desc=getItem(propKey,"p")
                    descStr=getlocal("equip_getReward",{name .. "*" .. 1})
                else
                    descStr=getlocal("getNewPropDesc")
                end
                local lb=GetTTFLabelWrap(descStr,G_t1,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(ccp(320,G_VisibleSizeHeight-130))
                -- lb:setColor(G_ColorYellowPro)
                layer:addChild(lb,11)


                if addStr then
                    lb:setPosition(ccp(320,G_VisibleSizeHeight-210))
                    local addLb=GetTTFLabelWrap(addStr,G_t5,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    addLb:setPosition(ccp(320,G_VisibleSizeHeight-160))
                    addLb:setColor(G_ColorEquipBlue)
                    layer:addChild(addLb,12)
                end

                
                local nameBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
                nameBg:setPosition(ccp(320,G_VisibleSizeHeight/2-100))
                layer:addChild(nameBg)

                local nameLb=GetTTFLabel(nameStr,G_t11)
                nameLb:setPosition(getCenterPoint(nameBg))
                -- nameLb:setColor(G_ColorYellowPro)
                nameBg:addChild(nameLb,11)

                if type==1 and heroIsExist==true and addSoulNum and addSoulNum>0 then
                    local existLb=GetTTFLabelWrap(getlocal("alreadyHasDesc",{addSoulNum}),25,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    existLb:setPosition(ccp(320,300))
                    existLb:setColor(G_ColorYellowPro)
                    layer:addChild(existLb,11)
                end

                local function ok( ... )
                    layer:removeFromParentAndCleanup(true)
                    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/lodingxin.jpg")
                    if callback then
                        callback()
                    end
                end

                local okItem=GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",ok,nil,getlocal("confirm"),G_t8)
                local okBtn=CCMenu:createWithItem(okItem)
                okBtn:setTouchPriority(-(layerNum)*20-2)
                okBtn:setAnchorPoint(ccp(1,0.5))
                okBtn:setPosition(ccp(320,150))
                layer:addChild(okBtn,11)
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
            layer:addChild(mIcon,11)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)

    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc1)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)

end


function G_recruitShowReward(item,layerNum,addTipStr,callbackFun)
    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)

    local function callback()
     
    end
    local sceneSp=LuaCCSprite:createWithFileName("scene/lodingxin.jpg",callback)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum)*20-1)
    layer:addChild(sceneSp)
    sceneSp:setColor(ccc3(80, 80, 80))
    -- if G_isIphone5()==true then
    --     sceneSp:setScaleY(1.2)
    -- end



    local function showParticle1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,10)

        local particleS2 = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup2.plist")
        particleS2:setPositionType(kCCPositionTypeFree)
        particleS2:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS2:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS2,11)
    end

    local function showParticle2()
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGlowup3.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
        particleS:setAutoRemoveOnFinish(true) -- 自动移除
        layer:addChild(particleS,12)
    end

    local function callback2()
        local mIcon
        if item.type=="h" then
            if item.eType=="h" then
                mIcon=heroVoApi:getHeroIcon(item.key,item.num)
            else
                mIcon=heroVoApi:getHeroIcon(item.key,1,false)
            end
        elseif item.type == "alienWeapon" then
            mIcon = alienWeaponVoApi:getWeaponIcon(item.weaponId,nil,true)
        else
            mIcon=G_getItemIcon(item,100,false,layerNum)
        end
        if mIcon then
            local function callback3()
                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                starParticleS:setScale(1.5)
                layer:addChild(starParticleS,20)
                

                local particleName = "public/superEquip/superEquipGetyellow.plist"
                local starParticleS = CCParticleSystemQuad:create(particleName)
                starParticleS:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
                starParticleS:setScale(1.8)
                layer:addChild(starParticleS)

                local descStr
                if item.type=="h" and item.eType=="h" then
                    descStr=getlocal("getNewHeroDesc")
                elseif item.type=="h" and item.eType=="s" then
                    descStr=getlocal("getNewSoulDesc")
                elseif item.type == "alienWeapon" then
                    descStr=getlocal("alienWeapon_composeGetNewWeapon")
                else
                    descStr=getlocal("getNewPropDesc")
                end
                local nameStr=item.name or ""
                if item.type=="h" and item.eType=="h" then

                elseif item.type == "alienWeapon" then
                    nameStr = alienWeaponVoApi:getWeaponName(item.weaponId)
                else
                    nameStr=nameStr.."x"..item.num
                end
                
                local titleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")

                local lb=GetTTFLabelWrap(descStr,G_t1,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(getCenterPoint(titleBg))
                titleBg:addChild(lb)

                titleBg:setPosition(ccp(320,G_VisibleSizeHeight-230))
                layer:addChild(titleBg,11)
                
                local nameBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
                nameBg:setPosition(ccp(320,G_VisibleSizeHeight/2-100))
                layer:addChild(nameBg)

                local nameLb=GetTTFLabel(nameStr,G_t11)
                nameLb:setPosition(getCenterPoint(nameBg))
                -- nameLb:setColor(G_ColorYellowPro)
                nameBg:addChild(nameLb,11)

                local function ok( ... )
                    layer:removeFromParentAndCleanup(true)
                    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/lodingxin.jpg")
                    if callbackFun then
                        callbackFun()
                    end
                end

                local okItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",ok,nil,getlocal("confirm"),G_t8)
                local okBtn=CCMenu:createWithItem(okItem)
                okBtn:setTouchPriority(-(layerNum)*20-2)
                okBtn:setAnchorPoint(ccp(1,0.5))
                okBtn:setPosition(ccp(320,200))
                layer:addChild(okBtn)
                
                if addTipStr ~= nil then
                    local addTipLb = GetTTFLabelWrap(addTipStr, G_t5,CCSize(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    addTipLb:setPosition(ccp(320,120))
                    -- addTipLb:setColor(G_ColorYellowPro)
                    layer:addChild(addTipLb)
                else
                    okBtn:setPosition(ccp(320,120))
                end
            end
            mIcon:setScale(0)
            mIcon:setPosition(ccp(320,G_VisibleSizeHeight/2+100))
            layer:addChild(mIcon,11)
            local ccScaleTo = CCScaleTo:create(0.6,150/mIcon:getContentSize().width)
            local ccScaleTo1 = CCScaleTo:create(0.1,(150+100)/mIcon:getContentSize().width)
            local ccScaleTo2 = CCScaleTo:create(0.1,150/mIcon:getContentSize().width)
            local callFunc3=CCCallFunc:create(callback3)
            local acArr=CCArray:create()
            acArr:addObject(ccScaleTo)
            acArr:addObject(ccScaleTo1)
            acArr:addObject(ccScaleTo2)
            acArr:addObject(callFunc3)
            local seq=CCSequence:create(acArr)
            mIcon:runAction(seq)
        end
    end
    local callFunPar1=CCCallFunc:create(showParticle1)
    local callFunPar2=CCCallFunc:create(showParticle2)

    local callFunc2=CCCallFunc:create(callback2)

    local delay=CCDelayTime:create(0.2)
    local acArr=CCArray:create()
    acArr:addObject(callFunPar1)
    acArr:addObject(delay)
    acArr:addObject(callFunPar2)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)

end


-- addHeight：新军事演习，部队面板要修改的
function G_addSelectTankLayer(type,layer,layerNum,callback,isLandTab,btnNum,notTouch,tPosY,ptb)
    -- print("G_addSelectTankLayer",type)
    require "luascript/script/componet/editTroopsLayerForPlane"
    local editLayer = editTroopsLayer:new()
    editLayer:initLayer(type,layer,layerNum,callback,isLandTab,btnNum,notTouch,tPosY,ptb)
    G_editLayer[type] = editLayer
end

-- 查看部队信息
function G_addTroopsInfoLayer(layer,layerNum,tankSlotVo,sy)
    require "luascript/script/componet/troopsInfoLayer"
    local infoLayer = troopsInfoLayer:new()
    infoLayer:initLayer(layer,layerNum,tankSlotVo,sy)
end

function G_addTouchSp(type,parent,id,num,layerNum,layer,isShowTank)

    if G_editLayer[type]~=nil then
        G_editLayer[type]:addTouchSp(type,parent,id,num,layerNum,layer,isShowTank)
        do return end
    end
    local function touchSpAdd()
        if isShowTank~=1 then
            do
                return
            end
        end
        -- 预设部队点击无效，则需要在这里添加部队的类型
        if type==18 or type==31 then
            do return end
        end
        if type==4 and allianceWarVoApi:getSelfOid()>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4008"),30)

            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        tankVoApi:deleteTanksTbByType(type,parent:getTag())
        local spA=parent:getChildByTag(2)
        spA:removeFromParentAndCleanup(true)

        if type==2 then
            local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
            local temLayer=tolua.cast(layer,"CCLayer")
            local fleetLb=temLayer:getChildByTag(19)
            fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
            fleetLb:setString(getlocal("fleetload",{fleetload}))
        end
        
    end
    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)
    
    local capInSet = CCRect(20, 20, 10, 10);
    local touchSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touchSpAdd)
    touchSp:setContentSize(CCSizeMake(parent:getContentSize().width, parent:getContentSize().height))
    --local scX=parent:getContentSize().width/touchSp:getContentSize().width
    --local scY=parent:getContentSize().height/touchSp:getContentSize().height
    --touchSp:setScaleX(scX)
    --touchSp:setScaleY(scY)
    touchSp:setPosition(getCenterPoint(parent))
    touchSp:setTouchPriority(-(layerNum-1)*20-5)
    touchSp:setIsSallow(true)
    --touchSp:setOpacity(0)
    addLayer:addChild(touchSp)

    print("aaaaaaaaa=",tankCfg[id].icon)
    local spAdd=LuaCCSprite:createWithSpriteFrameName(tankCfg[id].icon,touchSpAdd);
    spAdd:setScale(0.6)
    spAdd:setAnchorPoint(ccp(0,0.5));
    spAdd:setIsSallow(true)
    spAdd:setPosition(ccp(5,parent:getContentSize().height/2))
    spAdd:setTouchPriority(-(layerNum-1)*20-5)
    addLayer:addChild(spAdd)

    if isShowTank and isShowTank~=1 then
        touchSp:setTouchPriority(-(layerNum-1)*20-3)
        spAdd:setTouchPriority(-(layerNum-1)*20-3)
    end
    
    local cnOrDeXheightPos = nil
    local cnOrDeTheightPos = nil
    local cnOrDeXWidPos = nil
    local cnOrDeTNumheiPos = nil
    if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
        cnOrDeXheightPos=25
        cnOrDeXWidPos=25
        cnOrDeTheightPos=55
        cnOrDeTNumheiPos=40
    else
        cnOrDeXheightPos=40
        cnOrDeXWidPos=40
        cnOrDeTheightPos=50
        cnOrDeTNumheiPos=30
    end
    -- 没设置部队时预设部队显示空图片，则需要在这里添加部队的类型
    if type~=18 and type~=31 then
        local spDelect=LuaCCSprite:createWithSpriteFrameName("IconFault.png",touchSpAdd);
        spDelect:setAnchorPoint(ccp(0.5,0.5));
        spDelect:setPosition(ccp(parent:getContentSize().width-cnOrDeXWidPos,cnOrDeXheightPos))
        addLayer:addChild(spDelect)
    end
    
    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[id].name),22,CCSizeMake(170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
    soldiersLbName:setAnchorPoint(ccp(0,1));
    soldiersLbName:setPosition(ccp(spAdd:getContentSize().width*0.6+5,parent:getContentSize().height/2+cnOrDeTheightPos));
    addLayer:addChild(soldiersLbName,2);
    
    local soldiersLbNum = GetTTFLabel(num,22);
    soldiersLbNum:setAnchorPoint(ccp(0,0.5));
    soldiersLbNum:setPosition(ccp(spAdd:getContentSize().width*0.6+10,parent:getContentSize().height/2-cnOrDeTNumheiPos));
    addLayer:addChild(soldiersLbNum,2);

    if type==2 then
        local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
        local temLayer=tolua.cast(layer,"CCLayer")
        local fleetLb=temLayer:getChildByTag(19)
        fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
        fleetLb:setString(getlocal("fleetload",{fleetload}))
    end

end

function G_addHeroTouchSp(type,parent,hid,productOrder,layerNum,layer,isShowTank,isGary)

    if G_editLayer[type]~=nil then
        G_editLayer[type]:addHeroTouchSp(type,parent,hid,productOrder,layerNum,layer,isShowTank,isGary)
        do return end
    end

    local function touchSpAdd()
        if isShowTank==1 then
            do
                return
            end
        end
        -- 预设部队点击无效，则需要在这里添加部队的类型
        if type==18 or type==31 then
            do return end
        end
        if type==4 and allianceWarVoApi:getSelfOid()>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4008"),30)

            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        heroVoApi:deletTroopsByPos(parent:getTag()/10,type)
        local spA=parent:getChildByTag(2)
        spA:removeFromParentAndCleanup(true)

        if type==2 then
            local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
            local temLayer=tolua.cast(layer,"CCLayer")
            local fleetLb=temLayer:getChildByTag(19)
            fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
            fleetLb:setString(getlocal("fleetload",{fleetload}))
        end
        
    end
    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)
    
    local capInSet = CCRect(20, 20, 10, 10);
    local touchSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,touchSpAdd)
    touchSp:setContentSize(CCSizeMake(parent:getContentSize().width, parent:getContentSize().height))
    touchSp:setPosition(getCenterPoint(parent))
    touchSp:setTouchPriority(-(layerNum-1)*20-5)
    touchSp:setIsSallow(true)
    addLayer:addChild(touchSp)

    local spAdd=heroVoApi:getHeroIcon(hid,productOrder,isGary)
    spAdd:setScale(0.45)
    spAdd:setAnchorPoint(ccp(0,0.5));
    spAdd:setIsSallow(true)
    spAdd:setPosition(ccp(25,parent:getContentSize().height/2))
    spAdd:setTouchPriority(-(layerNum-1)*20-5)
    addLayer:addChild(spAdd)

    if isShowTank and isShowTank~=2 then
        touchSp:setTouchPriority(-(layerNum-1)*20-3)
        spAdd:setTouchPriority(-(layerNum-1)*20-3)
    end
    -- 没设置部队时预设部队显示空图片，则需要在这里添加部队的类型
    if type~=18 and type~=31 then
        local spDelect=LuaCCSprite:createWithSpriteFrameName("IconFault.png",touchSpAdd);
        spDelect:setAnchorPoint(ccp(0.5,0.5));
        spDelect:setPosition(ccp(parent:getContentSize().width-40,40))
        addLayer:addChild(spDelect)
    end
    
    local heroLbName = GetTTFLabelWrap(heroVoApi:getHeroName(hid).."LV."..heroVoApi:getHeroByHid(hid).level,22,CCSizeMake(170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop);
    heroLbName:setAnchorPoint(ccp(0,1));
    heroLbName:setPosition(ccp(spAdd:getContentSize().width*0.6+5,parent:getContentSize().height/2+50));
    addLayer:addChild(heroLbName,2);
    -- if isGary==1 then
    --     spAdd:setVisible(false)
    -- end

end
function G_getDeviceid()
    if G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007012" or G_curPlatName()=="9007013"  or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007019"  or G_curPlatName()=="9007021"  or G_curPlatName()=="9007023" or G_curPlatName()=="9006002" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009" or G_curPlatName()=="9001007" then
        return ""
    end
    if G_curPlatName()=="9003001" then
        local thetmpTb={}
        thetmpTb["action"]="getChannel"
        local thecjson=G_Json.encode(thetmpTb)
        local thechannelid = G_accessCPlusFunction(thecjson)
        if thechannelid and thechannelid~="" then
        local mainChannelID=Split(thechannelid,"_")[1]
            if mainChannelID and (mainChannelID=="8" or mainChannelID=="271" or mainChannelID=="12") then
                 return ""
            end
        end
    end
    local tmpTb={}
    tmpTb["action"]="getDeviceID"
    tmpTb["parms"]={}
    local cjson=G_Json.encode(tmpTb)
    local deviceid=G_accessCPlusFunction(cjson)
    if G_isIOS()==true then
        if deviceid==nil or deviceid=="" then
            --deviceid=CCUserDefault:sharedUserDefault():getStringForKey("iosuserdeviceid")
            deviceid=deviceHelper:getUserName()
            if deviceid=="" then
                deviceid=deviceHelper:guid()
                --CCUserDefault:sharedUserDefault():setStringForKey("iosuserdeviceid",deviceidd)
                --CCUserDefault:sharedUserDefault():flush()
                deviceid="IOS_"..deviceid
                deviceHelper:setUserName(deviceid..",") --存入机器
            else
                deviceid=Split(deviceid,",")[1]
            end
        else
            deviceid="IOS_"..deviceid
        end

    else
        deviceid="AND_"..deviceid
    end
    return deviceid
end

function G_sendGFdata()
    if base.gflogUrl~=nil then
        local platid=(base.platformUserId==nil and G_getTankUserName() or base.platformUserId)
        local deviceidd=G_getDeviceid()
        local url=base.gflogUrl.."/tank-gflog/tank-gflog/gfdata/tankKFLog.php?pid="..platid.."&uid="..playerVoApi:getUid().."&zoneid="..base.curZoneID.."&regdate="..playerVoApi:getRegdate().."&logindate="..base.serverTime.."&paycost="..playerVoApi:getbuycost().."&paynum="..playerVoApi:getbuyn().."&firstpaytime="..playerVoApi:getbuyts().."&deviceid="..deviceidd.."&platName="..G_curPlatName()
        HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url),"")
    end
                  local tmpTb={}
                  tmpTb["action"]="recordUserStep"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["step"]="8"
                  tmpTb["parms"]["create_time"]=""
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
                  
                  local tmpTb={}
                  tmpTb["action"]="recordUserStep"
                  tmpTb["parms"]={}
                  tmpTb["parms"]["step"]="8"
                  tmpTb["parms"]["create_time"]=tostring(playerVoApi:getRegdate())
                  local cjson=G_Json.encode(tmpTb)
                  G_accessCPlusFunction(cjson)
                  CCUserDefault:sharedUserDefault():setStringForKey("newuser_recordUserStep","recorded")


end
--聊天
--isShow 是否一定更新显示，初始化用true，
--showType 显示的聊天类型：1.世界，2.私聊，3.军团
--openShowType 打开显示哪个页签，0世界，1军团(默认)，2私聊
--newType 新增聊天标示的类型，军团跨服战是11
function G_initChat(parent,layerNum,isShow,showType,newType,posY,bgWidth,openShowType,highZOrder)
    local function chatHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        if newGuidMgr:isNewGuiding()==true then
            do return end
        end
        local tbArr={}
        --判断是否有工会
        local isHasAlliance=allianceVoApi:isHasAlliance()
        
        -- require "luascript/script/game/scene/gamedialog/chatDialog/chatDialog"
        require "luascript/script/game/scene/gamedialog/chatDialog/chatDialog"
        if base.chatNewUI2==1 then
            require "luascript/script/game/scene/gamedialog/chatDialogNew/chatDialogNew"
        end
        local td
        if newType==10000 then
            if isHasAlliance then
                tbArr={getlocal("battlefield"),getlocal("chat_alliance"),getlocal("chat_private")}
            else
                tbArr={getlocal("battlefield"),getlocal("chat_private")} 
            end
            if base.chatNewUI2==1 then
                td=chatDialogNew:new(10000)
            else
                td=chatDialog:new(10000)
            end
        else
            if isHasAlliance then
                tbArr={getlocal("local_war_all"),getlocal("chat_alliance"),getlocal("chat_private")}
            else
                tbArr={getlocal("local_war_all"),getlocal("chat_private")} 
            end
            if base.chatNewUI2==1 then
                td=chatDialogNew:new()
            else
                td=chatDialog:new()
            end
        end
        
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("chat"),true,layerNum+1)
        if newType==10000 then
            sceneGame:addChild(dialog,layerNum+2)
        else
            sceneGame:addChild(dialog,layerNum+1)
        end
        if openShowType then
            if openShowType>0 then
                if isHasAlliance then
                    td:tabClick(openShowType)
                elseif openShowType>1 then
                    td:tabClick(1)
                end
            end
        else
            if isHasAlliance then
                td:tabClick(1)
            end
        end
    end
    
    local m_chatBtn=GetButtonItem("mainBtnChat.png","mainBtnChat_Down.png","mainBtnChat_Down.png",chatHandler,nil,nil,nil)
    -- local m_chatBg=LuaCCScale9Sprite:createWithSpriteFrameName("mainChatBgSmall.png",CCRect(10,10,5,5),chatHandler)
    local chatBgPic = "mainChatBg.png"
    local chatBgRect = CCRect(10,10,5,5)
    if newType==17 then
        chatBgPic = "unionDrill_chatBg.png"
        chatBgRect = CCRect(55,13,2,2)
        m_chatBtn:setVisible(false)
    end
    local m_chatBg=LuaCCScale9Sprite:createWithSpriteFrameName(chatBgPic,chatBgRect,chatHandler)
    if posY==nil then
        posY=0
    end
    local scaleX=1
    if bgWidth then
        scaleX=bgWidth/(m_chatBtn:getContentSize().width/2+m_chatBg:getContentSize().width+5)
    end
    m_chatBtn:setAnchorPoint(ccp(1,0))
    local chatSpriteMenu=CCMenu:createWithItem(m_chatBtn)
    chatSpriteMenu:setPosition(ccp(G_VisibleSizeWidth,posY+5))
    chatSpriteMenu:setTouchPriority(-(layerNum-1)*20-6)
    if(highZOrder)then
        parent:addChild(chatSpriteMenu,highZOrder)
    else
    parent:addChild(chatSpriteMenu,11)
    end
    m_chatBtn:setScaleX(scaleX)
    
    m_chatBg:setAnchorPoint(ccp(0,0))
    m_chatBg:setIsSallow(false)
    m_chatBg:setTouchPriority(-(layerNum-1)*20-6)
    m_chatBg:setPosition(ccp(0,posY+5))
    if(highZOrder)then
        parent:addChild(m_chatBg,highZOrder - 1)
    else
    parent:addChild(m_chatBg,10)
    end
    m_chatBg:setScaleX(scaleX)
    if bgWidth then
        local wSpace=(G_VisibleSizeWidth-bgWidth)/2
        chatSpriteMenu:setPosition(ccp(G_VisibleSizeWidth-wSpace,posY))
        m_chatBg:setPosition(ccp(wSpace,posY+5))
    end

    G_setLastChat(m_chatBg,isShow,showType,newType)

    return m_chatBg,chatSpriteMenu
end
function G_setLastChat(m_chatBg,isShow,showType,newType)
    local tmpPosX = 5
    if newType==17 then
        tmpPosX = 23
    end
    if isShow==true or chatVoApi:getHasNewData(newType)==true then
        local chatVo=chatVoApi:getLast(showType)
        if chatVo and chatVo.subType then
            local isGm = false
            if GM_UidCfg and GM_UidCfg[chatVo.sender] == 1 then
                isGm = true
            end
            local typeStr,color,icon=chatVoApi:getTypeStr(chatVo.subType,nil,isGm)

            local params = chatVo.params
            local iconSp
            if params and params.pic ~= nil and params.pic ~= "" then
                local pic = params.pic
                if chatVo.sender==playerVoApi:getUid() then
                    pic = playerVoApi:getPic()
                end
                iconSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
            end

            local sizeSp=36
            local nameFontSize = 30
            local dimenWidth = 50
            if newType==17 then
                sizeSp = 30
                nameFontSize = 25
                dimenWidth = 60
            end
            if icon and m_chatBg then
                local m_labelLastType=m_chatBg:getChildByTag(11)
                if m_labelLastType then
                    m_labelLastType:removeFromParentAndCleanup(true)
                    m_labelLastType=nil
                end
                if iconSp then
                    m_labelLastType = iconSp
                else
                    m_labelLastType = CCSprite:createWithSpriteFrameName(icon)
                end
                typeScale=sizeSp/m_labelLastType:getContentSize().width
                m_labelLastType:setAnchorPoint(ccp(0.5,0.5))
                m_labelLastType:setPosition(ccp(tmpPosX+sizeSp/2,m_chatBg:getContentSize().height/2))
                m_chatBg:addChild(m_labelLastType,2)
                m_labelLastType:setScale(typeScale)
            end
            
            local nameStr=chatVoApi:getNameStr(chatVo.type,chatVo.subType,chatVo.senderName,chatVo.reciverName,chatVo.sender,chatVo.reciver)
            --nameStr=nameStr..":"
            local m_labelLastName
            if nameStr~=nil and nameStr~="" and chatVo.type<=3 and chatVo.contentType~=3 then
                nameStr=nameStr..":"
                m_labelLastName=m_chatBg:getChildByTag(12)
                if m_labelLastName then
                    m_labelLastName=tolua.cast(m_labelLastName,"CCLabelTTF")
                end
                if m_labelLastName then
                    m_labelLastName:setString(nameStr)
                    if color then
                       m_labelLastName:setColor(color)
                    end
                else
                    m_labelLastName=GetTTFLabel(nameStr,nameFontSize)
                    m_labelLastName:setAnchorPoint(ccp(0,0.5))
                    m_labelLastName:setPosition(ccp(tmpPosX+sizeSp,m_chatBg:getContentSize().height/2))
                    m_chatBg:addChild(m_labelLastName,2)
                    if color then
                       m_labelLastName:setColor(color)
                    end
                    m_labelLastName:setTag(12)
                end
            end
            
            local message=chatVo.content
            if message==nil then
                message=""
            end
            local msgFont=nil
            --处理ios表情在安卓不显示问题
            if G_isIOS()==false then
                if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
                    local tmpTb={}
                    tmpTb["action"]="EmojiConv"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["str"]=message
                    local cjson=G_Json.encode(tmpTb)
                    message=G_accessCPlusFunction(cjson)
                    msgFont=G_EmojiFontSrc
                end
            end

            local xPos=sizeSp+tmpPosX
            if m_labelLastName and chatVo.type<=3 then
                if chatVo.contentType==3 then
                    --m_labelLastName:setString(nameStr)
                    m_labelLastName:setString("")
                else
                    xPos=xPos+m_labelLastName:getContentSize().width
                end
            end
            --local tmpLb=GetTTFLabel(message,30)
            local m_labelLastMsg=m_chatBg:getChildByTag(13)
            if m_labelLastMsg then
                m_labelLastMsg=tolua.cast(m_labelLastMsg,"CCLabelTTF")
            end
            if m_labelLastMsg then
                m_labelLastMsg:setString(message)
                if msgFont then
                    m_labelLastMsg:setFontName(msgFont)
                end
            else
                --m_labelLastMsg=GetTTFLabel(message,30)
                m_labelLastMsg=GetTTFLabelWrap(message,nameFontSize,CCSizeMake(m_chatBg:getContentSize().width-100,35),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,msgFont)
                m_labelLastMsg:setAnchorPoint(ccp(0,0.5))
                m_labelLastMsg:setPosition(ccp(xPos,m_chatBg:getContentSize().height/2))
                m_chatBg:addChild(m_labelLastMsg,2)
                m_labelLastMsg:setTag(13)
            end
            m_labelLastMsg:setDimensions(CCSize(m_chatBg:getContentSize().width-xPos-dimenWidth,40))
            if chatVo.contentType and chatVo.contentType==2 then --战报
                m_labelLastMsg:setColor(G_ColorYellow)
            else
                m_labelLastMsg:setColor(color)
            end
            m_labelLastMsg:setPosition(ccp(xPos,m_chatBg:getContentSize().height/2))
  
        end
        
        if newType==10000 then
            local openChatDialog
            if base.commonDialogOpened_WeakTb and base.commonDialogOpened_WeakTb["chatDialog"] then
                openChatDialog=base.commonDialogOpened_WeakTb["chatDialog"]
            end
            if (openChatDialog and openChatDialog.selectedTabIndex==0) then
            else
                chatVoApi:setNoNewData(newType)
            end
        else
            chatVoApi:setNoNewData(newType)
        end
    end
end


function G_getPointStr(str,width,size)
    -- str="aa啊啊啊啊啊aaaa啊wwwlll啊啊啊"
    local fmtStr=str
    local strLb=GetTTFLabel(str,size)
    if strLb:getContentSize().width>width then
        local len = #str
        local left = len
        local cnt = 0
        local arr={0,0xc0,0xe0,0xf0,0xf8,0xfc}
        while left ~= 0 do
            local tmp=string.byte(str,-left)
            local i=#arr;
            while arr[i] do
                if tmp>=arr[i] then 
                    left=left-i
                    break
                end
                i=i-1
            end
            
            local tmpStr=string.sub(str,1,len-left)
            local tmpLb=GetTTFLabel(tmpStr.."...",size)
            if tmpLb:getContentSize().width>width then
                return fmtStr
            else
                fmtStr=tmpStr.."..."
            end
        end
    end
    return fmtStr
end

--获取第几个阵型的坦克和将领
function G_getFormationByIndex(index,type)
    local tank={{},{},{},{},{},{}}
    local hero={0,0,0,0,0,0}
    local equipId = nil
    local planePos = 0 -- 大飞机
    local sequipSkill = nil
    local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local aiTb={}
    local airShipId=nil
    local mechaId=nil
    local isSaved=false
    if index then
        local key=zoneId.."@"..uid.."@"..index
        -- 如果是鸿蒙子平台，key的开头必须是字母
        if G_checkShow3kModeBtn() == true then
            key = "formation@"..key
        end
        local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
        print("valueStr",valueStr)

        -- 部分玩家本地保存的部队数据有可能ai部队位置和技能位置反了，如果保存的技能数据里有逗号，说明是存的AI部队，需要清掉这个部队
        if valueStr and valueStr~="" then
            local arr=Split(valueStr,"@")
            if arr and arr[6] and base.seTechTreeSwitch==1 then
                local skillId = arr[6]
                if skillId and skillId~="" then
                    local isError=string.find(skillId, ",")~=nil
                    if isError then
                        
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ai_error_tips"),30)

                        local key=zoneId.."@"..uid.."@"..index
                        CCUserDefault:sharedUserDefault():setStringForKey(key,"")
                        CCUserDefault:sharedUserDefault():flush()

                        print("error...........", valueStr)
                        valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
                        print("clean............", valueStr)
                    end
                end
            end
        end

        if valueStr and valueStr~="" then
            local arr=Split(valueStr,"@")
            local tType
            if arr and arr[3] then
                tType=tonumber(arr[3])
            end
            if arr and arr[4] and base.superEquipSwitch==1 then
                equipId = arr[4]
                isSaved=true
            end
            -- 大飞机
            if arr and arr[5] and base.plane==1 then
                local pId = arr[5]
                if pId and tonumber(pId) and tonumber(pId)~=0 then
                    pId=tonumber(pId)
                    local canUse=planeVoApi:checkEquipCanUse(type,pId)
                    if canUse==true then
                        planePos=pId
                    end
                end
                isSaved=true
            end
            -- 装备科技技能
            if arr and arr[6] and base.seTechTreeSwitch==1 then
                local skillId = arr[6]
                if skillId and skillId~="" then
                    if redEquipVoApi:checkSkillHasAttack(skillId)==false and redEquipVoApi:checkSkillOccupyForBigWar(type,skillId)==false then
                        sequipSkill = skillId
                    end
                end
                isSaved=true
            end
            if arr and arr[1] then
                if G_Json.decode(arr[1]) then
                    tank = G_Json.decode(arr[1])
                end
                if G_Json.decode(arr[2]) then
                    hero=G_Json.decode(arr[2])
                    for k,v in pairs(hero) do
                        if v then
                            if tostring(v)=="0" then
                                hero[k]=0
                            else
                                local atkHero=heroVoApi:allAtkHero()
                                for _,hid in pairs(atkHero) do
                                    if v==hid then
                                        hero[k]=0
                                    end
                                end
                                --检测世界大战其他部队是否设置该英雄，有则不能再设置
                                if type and type>=13 and type<=15 then
                                    for i=1,3 do
                                        local hType=i+12
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getWorldWarHeroList(i))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                --检测平台战其他部队是否设置该英雄，有则不能再设置
                                elseif type and type>=21 and type<=23 then
                                    for i=1,3 do
                                        local hType=i+20
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getPlatWarHeroList(i))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                --检测抵抗叛军其他部队是否设置该英雄，有则不能再设置   
                                elseif type and type>=G_troopType_defenceEnemy_troop1 and type<=G_troopType_defenceEnemy_troop4 then
                                    for i=1,3 do
                                        local hType=(G_troopType_defenceEnemy_troop1 - 1 + i)
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getDefenceEnemyHeroList(i))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                -- 贸易战个人护航
                                elseif type and type>=G_FIGHT_TYPE_tradeWar_pTrade1 and type<=G_FIGHT_TYPE_tradeWar_pTrade5 then
                                    for i=1,5 do
                                        local hType=(G_FIGHT_TYPE_tradeWar_pTrade1 - 1 + i)
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getHeroTroopsByType(hType))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                -- 贸易战军团护航
                                elseif type and type>=G_FIGHT_TYPE_tradeWar_aTrade1 and type<=G_FIGHT_TYPE_tradeWar_aTrade3 then
                                    for i=1,3 do
                                        local hType=(G_FIGHT_TYPE_tradeWar_aTrade1 - 1 + i)
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getHeroTroopsByType(hType))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                -- 贸易战军团掠夺
                                elseif type and type>=G_FIGHT_TYPE_tradeWar_aRob1 and type<=G_FIGHT_TYPE_tradeWar_aRob3 then
                                    for i=1,3 do
                                        local hType=(G_FIGHT_TYPE_tradeWar_aRob1 - 1 + i)
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getHeroTroopsByType(hType))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                -- 王者之争3v3 荣誉对决
                                elseif type and type>=G_FIGHT_TYPE_trioWar1 and type<=G_FIGHT_TYPE_trioWar3 then
                                    for i=1,3 do
                                        local hType=(G_FIGHT_TYPE_trioWar1 - 1 + i)
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getHeroTroopsByType(hType))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                --远征
                                elseif type and type==11 then
                                    local deadHero=expeditionVoApi:getDeadHero()
                                    if deadHero and SizeOfTable(deadHero)>0 then
                                        for k,v in pairs(deadHero) do
                                            for m,n in pairs(hero) do
                                                if n and v and n==v then
                                                    hero[m]=0
                                                end
                                            end
                                        end
                                    end
                                --检测群雄争霸其他部队是否设置该英雄，有则不能再设置
                                elseif type and type>=24 and type<=27 then
                                    for i=1,3 do
                                        local hType=i+23
                                        if type~=hType then
                                            local hh=G_clone(heroVoApi:getServerWarLocalHeroList(i))
                                            if hh and SizeOfTable(hh)>0 then
                                                for m,n in pairs(hh) do
                                                    if n and n==v then
                                                        hero[k]=0
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    isSaved=true
                end
                if tank and next(tank) then
                    local maxTroopsNum=tonumber(playerVoApi:getTotalTroops(type, nil, true))

                    -- 超级装备的带兵量
                    if equipId and equipId~="0" then
                        if superEquipVoApi:checkEquipCanUse(type,equipId)==true then
                            maxTroopsNum = maxTroopsNum + superEquipVoApi:getTroopsAddById(equipId)
                        else
                            equipId = "0"
                        end
                    end

                    -- 飞艇的带兵量
                    if arr and arr[8] and G_checkSwitchOpen("warAirShip")==true then
                        local saveAirship = arr[8]
                        if saveAirship then
                            local canFight = warAirShipTroopsVoApi:checkCanFight(type, nil, saveAirship)
                            if canFight == true then
                                local airshipAddNum = warAirShipVoApi:getTroopsAddById(saveAirship, "add")
                                maxTroopsNum = maxTroopsNum + airshipAddNum
                            end
                        end
                    end

                    -- 机甲的带兵量
                    if arr and arr[9] and G_checkSwitchOpen("mechaSwitch")==true then
                        local saveMechaId = arr[9]
                        if saveMechaId then
                            local canFight = mechaTroopsVoApi:checkCanFight(tType, saveMechaId)
                            if canFight == true then
                                local mechaAddNum = mechaVoApi:getMechaAddTroopNum(saveMechaId)
                                maxTroopsNum = maxTroopsNum + mechaAddNum
                            end
                        end
                    end

                    local allTanks=G_clone(tankVoApi:getAllTanks())
                    if tType and tType>=7 and tType<=9 and type and type>=7 and type<=9 then
                        if serverWarPersonalCfg and serverWarPersonalCfg.tankeTransRate then
                            local multiple=serverWarPersonalCfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                            local serverWarTempTanks=tankVoApi:getServerWarTempTanks()
                            for k,v in pairs(serverWarTempTanks) do
                                if v and v[1] and v[2] then
                                    local tid=v[1]
                                    local num=tonumber(v[2])
                                    if allTanks[tid] and allTanks[tid][1] then
                                        allTanks[tid][1]=allTanks[tid][1]+num
                                    else
                                        if allTanks[tid]==nil then
                                            allTanks[tid]={}
                                        end
                                        allTanks[tid][1]=num
                                    end
                                end
                            end
                        end
                    elseif tType and tType>=13 and tType<=15 and type and type>=13 and type<=15 then
                        if worldWarCfg and worldWarCfg.tankeTransRate then
                            local multiple=worldWarCfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                            local worldWarTempTanks=tankVoApi:getWorldWarTempTanks()
                            for k,v in pairs(worldWarTempTanks) do
                                if v and v[1] and v[2] then
                                    local tid=v[1]
                                    local num=tonumber(v[2])
                                    if allTanks[tid] and allTanks[tid][1] then
                                        allTanks[tid][1]=allTanks[tid][1]+num
                                    else
                                        if allTanks[tid]==nil then
                                            allTanks[tid]={}
                                        end
                                        allTanks[tid][1]=num
                                    end
                                end
                            end
                        end
                    elseif tType and tType==17 and type and type==17 then
                        if localWarCfg and localWarCfg.tankeTransRate then
                            local multiple=localWarCfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                            -- local worldWarTempTanks=tankVoApi:getWorldWarTempTanks()
                            -- for k,v in pairs(worldWarTempTanks) do
                            --     if v and v[1] and v[2] then
                            --         local tid=v[1]
                            --         local num=tonumber(v[2])
                            --         if allTanks[tid] and allTanks[tid][1] then
                            --             allTanks[tid][1]=allTanks[tid][1]+num
                            --         else
                            --             if allTanks[tid]==nil then
                            --                 allTanks[tid]={}
                            --             end
                            --             allTanks[tid][1]=num
                            --         end
                            --     end
                            -- end
                        end
                    elseif tType and tType>=21 and tType<=23 and type and type>=21 and type<=23 then
                        if platWarCfg and platWarCfg.tankeTransRate then
                            local multiple=platWarCfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                            local platWarTempTanks=tankVoApi:getPlatWarTempTanks()
                            for k,v in pairs(platWarTempTanks) do
                                if v and v[1] and v[2] then
                                    local tid=v[1]
                                    local num=tonumber(v[2])
                                    if allTanks[tid] and allTanks[tid][1] then
                                        allTanks[tid][1]=allTanks[tid][1]+num
                                    else
                                        if allTanks[tid]==nil then
                                            allTanks[tid]={}
                                        end
                                        allTanks[tid][1]=num
                                    end
                                end
                            end
                        end
                    elseif tType and tType>=24 and tType<=27 and type and type>=24 and type<=27 then
                        if serverWarLocalCfg and serverWarLocalCfg.tankeTransRate then
                            local multiple=serverWarLocalCfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                            local serverWarLocalTempTanks=tankVoApi:getServerWarLocalTempTanks()
                            for k,v in pairs(serverWarLocalTempTanks) do
                                if v and v[1] and v[2] then
                                    local tid=v[1]
                                    local num=tonumber(v[2])
                                    if allTanks[tid] and allTanks[tid][1] then
                                        allTanks[tid][1]=allTanks[tid][1]+num
                                    else
                                        if allTanks[tid]==nil then
                                            allTanks[tid]={}
                                        end
                                        allTanks[tid][1]=num
                                    end
                                end
                            end
                        end
                    elseif tType and tType==32 and type and type==32 then
                        if allianceWar2Cfg and allianceWar2Cfg.tankeTransRate then
                            local multiple=allianceWar2Cfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                        end
                    elseif tType and tType==10 then
                        if serverWarTeamCfg and serverWarTeamCfg.tankeTransRate then
                            local multiple=serverWarTeamCfg.tankeTransRate
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                        end
                    elseif type and type==11 then --远征
                        local deadTank=expeditionVoApi:getDeadTank()
                        if deadTank then
                            for k,v in pairs(deadTank) do
                                if v and v.id and v.num then
                                    local tankId=(tonumber(v.id) or tonumber(RemoveFirstChar(v.id)))
                                    if allTanks and allTanks[tankId] and allTanks[tankId][1] then
                                        allTanks[tankId][1]=allTanks[tankId][1]-v.num
                                        if allTanks[tankId][1]<0 then
                                            allTanks[tankId][1]=0
                                        end
                                    end
                                end
                            end
                        end
                    elseif type==G_FIGHT_TYPE_narrowBattle then
                        if narrowBattleVoApi then
                            local multiple=narrowBattleVoApi:getCfg("exchangeRate")
                            for k,v in pairs(allTanks) do
                                if v and v[1] then
                                    local num=tonumber(v[1]) or 0
                                    allTanks[k][1]=num*multiple
                                end
                            end
                            local tempTanks=tankVoApi:getOtherWarTempTanks(type)
                            for k,v in pairs(tempTanks) do
                                if v and v[1] and v[2] then
                                    local tid=v[1]
                                    local num=tonumber(v[2])
                                    if allTanks[tid] and allTanks[tid][1] then
                                        allTanks[tid][1]=allTanks[tid][1]+num
                                    else
                                        if allTanks[tid]==nil then
                                            allTanks[tid]={}
                                        end
                                        allTanks[tid][1]=num
                                    end
                                end
                            end
                            allTanks = narrowBattleVoApi:fleetFilter(allTanks,type)
                        end
                    elseif type and ((type>=G_FIGHT_TYPE_tradeWar_pTrade1 and type<=G_FIGHT_TYPE_tradeWar_pTrade5) or (type>=G_FIGHT_TYPE_tradeWar_aTrade1 and type<=G_FIGHT_TYPE_tradeWar_aTrade3) or (type>=G_FIGHT_TYPE_tradeWar_aRob1 and type<=G_FIGHT_TYPE_tradeWar_aRob3) or (type>=G_FIGHT_TYPE_trioWar1 and type<=G_FIGHT_TYPE_trioWar3)) then
                        allTanks = tankVoApi:getCanUseTroop(type, allTanks)
                    end
                    local heroAddTroopsTb = heroVoApi:getHeroAddTroops(hero, tank)
                    for k,v in pairs(tank) do
                        if v and v[1] and v[2] then
                            local tid=v[1]
                            local num=tonumber(v[2]) or 0
                            local canUseNum=0
                            if allTanks and allTanks[tid] then
                                canUseNum=allTanks[tid][1] or 0
                                if maxTroopsNum and canUseNum>(maxTroopsNum + heroAddTroopsTb[k]) then
                                    canUseNum=(maxTroopsNum + heroAddTroopsTb[k])
                                end
                                if num>canUseNum then
                                    tank[k][2]=canUseNum
                                end
                                if canUseNum==0 then
                                    tank[k]={}
                                else
                                    allTanks[tid][1]=allTanks[tid][1]-tank[k][2]
                                end
                            else
                                tank[k]={}
                            end
                        end
                    end
                    isSaved=true
                end
            end
            -- ai
            if arr and arr[7] and arr[7]~="" and #arr[7]>12 and string.find(arr[7],"_")==nil and base.AITroopsSwitch==1 then
                aiTb=G_Json.decode(arr[7])
                if aiTb then
                    aiTb=AITroopsFleetVoApi:filterAiTb2(type, tank, aiTb)
                    isSaved=true
                end
            end

            if arr and arr[8] and G_checkSwitchOpen("warAirShip")==true then
                local saveAirship = arr[8]
                if saveAirship == "" then
                    saveAirship = nil
                end
                if saveAirship then
                    local canFight = warAirShipTroopsVoApi:checkCanFight(type, nil, saveAirship)
                    if canFight == true then
                        airShipId = saveAirship
                    end
                    isSaved=true
                end
            end

            if arr and arr[9] and G_checkSwitchOpen("mechaSwitch")==true then
                local saveMechaId = arr[9]
                if saveMechaId == "" then
                    saveMechaId = nil
                end
                if saveMechaId and mechaTroopsVoApi:checkCanFight(type, saveMechaId) then
                    mechaId = saveMechaId
                    isSaved=true
                end
            end
        end
    end
    print("isSaved,tank,hero,equipId,planePos,sequipSkill,aiTb,airShipId,mechaId", isSaved,tank,hero,equipId,planePos,sequipSkill,aiTb,airShipId,mechaId)
    return isSaved,tank,hero,equipId,planePos,sequipSkill,aiTb,airShipId,mechaId
end
--保存第几个阵型的坦克和将领
function G_setFormationByIndex(index,tankTb,heroTb,equipId,type,planePos,sequipSkill,aiTb,airShipId,mechaId)
    if index then
        local tank={{},{},{},{},{},{}}
        local hero={0,0,0,0,0,0}
        local equip = 0
        local plane = 0
        local equipSkill = nil
        if tankTb and SizeOfTable(tankTb)>0 then
            tank=tankTb
        end
        if heroTb and SizeOfTable(heroTb)>0 then
            hero=heroTb
        end
        if base.superEquipSwitch==1 and equipId then
            equip = equipId
        end
        if base.plane==1 and planePos then
            plane = planePos
            if plane==nil then
                plane=0
            end
        end
        if base.seTechTreeSwitch==1 and sequipSkill then
            equipSkill = sequipSkill
        end

        local zoneId=base.curZoneID
        local uid=playerVoApi:getUid()
        local key=zoneId.."@"..uid.."@"..index
        local valueStr=G_Json.encode(tank).."@"..G_Json.encode(hero).."@"..type.."@"..equip.."@"..plane
        if equipSkill then
            valueStr = valueStr.."@"..equipSkill
        else
            valueStr = valueStr.."@"
        end
        valueStr=valueStr.."@"..G_Json.encode(aiTb)
        -- local airShipId=warAirShipTroopsVoApi:getTempAirShipId(type)
        if airShipId then
            valueStr=valueStr.."@"..airShipId
        else
            valueStr = valueStr.."@"
        end
        if mechaId then
            valueStr=valueStr.."@"..mechaId
        else
            valueStr = valueStr.."@"
        end
        print("troops.....save", valueStr)
        -- 如果是鸿蒙子平台，key的开头必须是字母
        if G_checkShow3kModeBtn() == true then
            key = "formation@"..key
        end
        CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function G_getchannelID()

    local tmpTb={}
    tmpTb["action"]="getChannel"
    tmpTb["parms"]={}

    local cjson=G_Json.encode(tmpTb)

    return G_accessCPlusFunction(cjson)
end


function G_getResourceIcon(rkey)
    local picStr
    if rkey == "gem" or rkey =="gems" then
        picStr="IconGold.png"
    elseif rkey == "r1" then
        picStr="IconCopper.png"
    elseif rkey == "r2" then
        picStr="IconOil.png"
    elseif rkey == "r3" then
        picStr="IconIron.png"
    elseif rkey == "r4" then
        picStr="IconOre.png"
    elseif rkey == "gold" then
        picStr="IconCrystal-.png"
    end
    return picStr
end



-- function G_getPropStr(pidTab,nameTab)
--     local index=0
--     if pidTab then
--         for _,range in pairs(pidTab) do
--             local minPid=range[1]
--             local maxPid=range[2]
--             if maxPid==nil then
--                 maxPid=minPid
--             end
--             for pid=minPid,maxPid do
--                 index=index+1
--                 local propName='sample_prop_name_'..pid..'="'..nameTab[index]..'",'
--                 print(propName)
                
--                 local propDesc='sample_prop_des_'..pid..'="#shiyonghouhuode#'
--                 local cfg=propCfg["p"..pid]
--                 if cfg.useGetProp then
--                     for _,item in pairs(cfg.useGetProp) do
--                         local propId=item[1]
--                         local num=item[2]
--                         propDesc=propDesc..'#'..propCfg[propId].name..'#*'..num..'，'
--                     end
--                 end
--                 if cfg.useGetTroops then
--                     for tankId,num in pairs(cfg.useGetTroops) do
--                         local tid=tonumber(RemoveFirstChar(tankId))
--                         propDesc=propDesc..'#'..tankCfg[tid].name..'#*'..num..'，'
--                     end
--                 end
--                 if cfg.useGetAccessoryProp then
--                     for accId,num in pairs(cfg.useGetAccessoryProp) do
--                         propDesc=propDesc..'#'..accessoryCfg.propCfg[accId].name..'#*'..num..'，'
--                     end
--                 end
--                 if cfg.useGetResource then
--                     local itemTb=FormatItem({u=cfg.useGetResource})
--                     for _,item in pairs(itemTb) do
--                         local key=item.key
--                         local localKey
--                         if key=="r1" then
--                             localKey="metal"
--                         elseif key=="r2" then
--                             localKey="oil"
--                         elseif key=="r3" then
--                             localKey="silicon"
--                         elseif key=="r4" then
--                             localKey="uranium"
--                         elseif key=="gold" then
--                             localKey="money"
--                         elseif key=="gem" or key=="gems" then
--                             localKey="gem"
--                         elseif key=="exp" then
--                             localKey="sample_general_exp"
--                         elseif key=="honors" then
--                             localKey="honor"
--                         elseif key=="energy" then
--                             localKey="energy"
--                         end
--                         propDesc=propDesc..'#'..localKey..'#*'..item.num..'，'
--                     end
                    
--                 end
--                 propDesc=string.sub(propDesc,1,-4)
--                 propDesc=propDesc..'",'
--                 print(propDesc)
--             end
--         end
--     end
-- end



function G_isSendAchievementToGoogle()

    if G_curPlatName()=="androidarab" and G_Version>2 and base.loginAccountType==3 then
           return true
    end
    
    return false
end



--技能名字
function G_getPropertyStr(attrType)
    if attrType and playerCfg.property and playerCfg.property[attrType] then
        local key=playerCfg.property[attrType]
        return getlocal("property_"..key)
    end
    return ""
end

function G_isShowLineSprite()--是否显示行军路线
    if LineSprite~=nil then
        return true
    end
    return false
end

function G_isShowChatLook() --是否显示聊天表情

    if platCfg.platCfgisShowChatLook[G_curPlatName()]~=nil then
        if LuaRichText~=nil  then
            return true
        end
    end
    return false
end

function G_formatChatMsgForChatLook(msg,color)
    local msgarr=CCArray:create()
    local colorarr=CCArray:create()

    local bqtb={}
    -- 获取表情总数
    local chatLookCount = G_getChatLookCount()
    for k=1,chatLookCount do
        msg=string.gsub(msg,"＃"..k.."＃","#"..getlocal("chat_look_name_"..k).."#")
        msg=string.gsub(msg,"＃"..k.." #","#"..getlocal("chat_look_name_"..k).."#")
        msg=string.gsub(msg,"# "..k.."＃","#"..getlocal("chat_look_name_"..k).."#")
        msg=string.gsub(msg,"# "..k.." #","#"..getlocal("chat_look_name_"..k).."#")
        
        msg=string.gsub(msg,"#"..k.."#","#"..getlocal("chat_look_name_"..k).."#")
        msg=string.gsub(msg,"#"..k.." #","#"..getlocal("chat_look_name_"..k).."#")
        msg=string.gsub(msg,"# "..k.."#","#"..getlocal("chat_look_name_"..k).."#")
        msg=string.gsub(msg,"# "..k.." #","#"..getlocal("chat_look_name_"..k).."#")
        
        bqtb["#"..getlocal("chat_look_name_"..k).."#"]="<rayimg>chat_look_"..k..".png"
    end

    -- local bqtb={["#大笑#"]="<rayimg>Icon_prompt_14.png",["#你妹#"]="<rayimg>ship/zd.png",["#哈哈#"]="<rayimg>ship/zd.png"}

     local tb={msg}

    for kk,vv in pairs(bqtb) do
    while true do
        local tmpTb={}
        local hasBQ=false

                for k,v in pairs(tb) do

                    local sidx,eidx=string.find(v,kk)
                    if sidx~=nil then
                         hasBQ=true
                         table.insert(tmpTb,string.sub(v,1,sidx-1))
                         table.insert(tmpTb,vv)
                         table.insert(tmpTb,string.sub(v,eidx+1))
                    else
                         table.insert(tmpTb,v)
                    end
                end


        tb={}
        
        for k,v in pairs(tmpTb) do
             if v~="" then
                table.insert(tb,v)
             end
        end

        if hasBQ==false then
             break
        end
    end
    end
    
    for k,v in pairs(tb) do
        msgarr:addObject(CCString:create(v))
        local luaobj=LuaObject:create()
        luaobj:setColor(color)
        colorarr:addObject(luaobj)
    end

    
    return msgarr,colorarr
end



function G_sendAsynHttpRequestNoResponse(url)
    --[[]if tonumber(base.curZoneID)==1000 then
        url=G_stringGsub(url,"/tank%-server/","/tank-server-test/")
    end--]]
    deviceHelper:luaPrint("url~~~~~~~~~~1:"..url)
    -- print("url",url)
    HttpRequestHelper:sendAsynHttpRequest(G_getIsMustHttps(url),"")
end

function G_sendHttpRequest(url,parms,requestParmTB)
   --[[] if tonumber(base.curZoneID)==1000 then
        url=G_stringGsub(url,"/tank%-server/","/tank-server-test/")
    end--]]
    deviceHelper:luaPrint("url~~~~~~~~~~2:"..url)
    -- print("url",url)
    url=G_getIsMustHttps(url)
    if string.find(url,"?")==nil then
       url = url.."?"
    end
    if requestParmTB and type(requestParmTB) == "table" then
        requestParmTB["rayjoy_thief"] = 1
        url = url..G_getEncodeStr(requestParmTB)
    else
        url = url.."&rayjoy_thief=1"
    end

    local retstr= HttpRequestHelper:sendHttpRequest(url,parms)
    local stidx=string.find(retstr,"rayjoy_thief_start")
      if stidx~=nil then
            retstr=string.sub(retstr,stidx+18)
            local edidx=string.find(retstr,"rayjoy_thief_end")
            retstr=string.sub(retstr,1,edidx-1)
      end
      return retstr
end

function G_sendHttpRequestPost(url,parms,requestParmTB)
    --[[]if tonumber(base.curZoneID)==1000 then
        url=G_stringGsub(url,"/tank%-server/","/tank-server-test/")
    end--]]
    deviceHelper:luaPrint("url~~~~~~~~~~3:"..url)
    -- print("url",url)
    url=G_getIsMustHttps(url)
    local reqStr = parms=="" and "rayjoy_thief=1" or parms.."&rayjoy_thief=1"
    if requestParmTB and type(requestParmTB) == "table" then
        requestParmTB["rayjoy_thief"] = 1
        reqStr = G_getEncodeStr(requestParmTB)
    end
    local retstr= HttpRequestHelper:sendHttpRequestPost(url,reqStr)
    -- print("request http",url.."?"..reqStr)
    -- print("retstr",retstr)
    local stidx=string.find(retstr,"rayjoy_thief_start")
      if stidx~=nil then
            retstr=string.sub(retstr,stidx+18)
            local edidx=string.find(retstr,"rayjoy_thief_end")
            retstr=string.sub(retstr,1,edidx-1)
      end
    return retstr
end

G_httpAsynQueue={}      --异步请求排序队列

--http 异步请求
--param url: 请求的url
--param params: 请求参数
--param callback: 回调函数
--param type: 1是get, 2是post, 默认是get
function G_sendHttpAsynRequest(url,params,callback,type)
    -- if G_isTestServer() then
    --     url = G_stringGsub(url, "/tank%-server/", "/tank-server-test/")
    -- end
    -- deviceHelper:luaPrint("url === "..G_getIsMustHttps(url))
    -- print("url",url)
    if(params == nil)then
        params = ""
    end
    -- print("params === ",params)
    if(HttpRequestHelper:shared().sendAsynHttpRequestPost==nil or HttpRequestHelper:shared().sendAsynHttpRequestGet==nil)then
        if(callback)then
            callback("", -1)
        end
        do return end
    end
    if(#G_httpAsynQueue == 0)then
        if(type==2)then
            HttpRequestHelper:shared():sendAsynHttpRequestPost(G_getIsMustHttps(url), params)
        else
            HttpRequestHelper:shared():sendAsynHttpRequestGet(G_getIsMustHttps(url), params)
        end
    end
    local asynData={time = base.serverTime, url = url, params = params, type = type, callback = callback}
    table.insert(G_httpAsynQueue, asynData)
end

--异步http请求的回调
--result: 0表示成功, 1表示不成功
--data: 返回的数据
--url: 请求的url
--params: 请求的参数
function G_HttpAsynCallBackHandler(result,data,url,params)
    -- local stidx = string.find(data, "rayjoy_thief_start")
    -- if stidx ~= nil then
    --     data = string.sub(data, stidx + 18)
    --     local edidx = string.find(data, "rayjoy_thief_end")
    --     data = string.sub(data, 1, edidx - 1)
    -- end
    --如果排在队列最前面的请求与返回值不一致, 那就当是过期请求, 无视
    if(G_httpAsynQueue[1] == nil)then
        do return end
    end
    local newUrl
    local fistPos, lastPos = string.find(url, "https")
    if fistPos == 1 and lastPos == 5 then
        newUrl = string.gsub(url, "https", "http", 1)
    else
        newUrl = string.gsub(url, "http", "https", 1)
    end
    local callFunc = G_httpAsynQueue[1].callback
    if(callFunc)then
        callFunc(data, result)
    end
    table.remove(G_httpAsynQueue, 1)
    --旧的处理完, 开始处理下一个请求
    local asynData = G_httpAsynQueue[1]
    if(asynData)then
        while(#G_httpAsynQueue > 0 and(asynData == nil or asynData.url == nil or asynData.params == nil))do
            table.remove(G_httpAsynQueue, 1)
            asynData = G_httpAsynQueue[1]
        end
        if(asynData)then
            local urlNew = asynData.url
            local paramNew = asynData.params
            local typeNew = asynData.type
            if(typeNew == 2)then
                HttpRequestHelper:shared():sendAsynHttpRequestPost(urlNew, paramNew)
            else
                HttpRequestHelper:shared():sendAsynHttpRequestGet(urlNew, paramNew)
            end
        end
    end
end

--定时检查并清除http异步请求队列中的超时请求
function G_checkAsynHttpTb()
    local flag = false
    local asynData = G_httpAsynQueue[1]
    if(asynData)then
        while(#G_httpAsynQueue > 0 and(asynData == nil or asynData.url == nil or asynData.params == nil or asynData.time < base.serverTime - 30))do
            table.remove(G_httpAsynQueue, 1)
            asynData = G_httpAsynQueue[1]
            flag = true
        end
    end
    if(flag)then
        asynData = G_httpAsynQueue[1]
        if(asynData)then
            local urlNew = asynData.url
            local paramNew = asynData.params
            local typeNew = asynData.type
            if(typeNew == 2)then
                HttpRequestHelper:shared():sendAsynHttpRequestPost(urlNew, paramNew)
            else
                HttpRequestHelper:shared():sendAsynHttpRequestGet(urlNew, paramNew)
            end
        end
    end
end

--------以上是全局方法





global={
    lastPlayMouseClickEffectTime=0,
    waitLayer=nil,
    netWaitLayer=nil,
    waitParent=nil,
    lastWaitTime=0,
    loginTickHandler,
    exitForAndroidFlag=0,
    rechargeFailedNoticed=false,
    accountIsBind=false, --账号是否是绑定过的账号，快用等平台会传给游戏
    hasAllianceFunc=true,
}

function global:tick()
end

function global:showLoginLoading(showAnim)
    if self.waitLayer~=nil then
        do return end
    end
    if G_loadingIsShowing~=nil and G_loadingIsShowing==true then
        do return end
    else
        G_loadingIsShowing = true
    end
    self.waitLayer=CCLayer:create()
    self.waitLayer:setTouchEnabled(true)
    self.waitLayer:setBSwallowsTouches(true)
    self.waitLayer:setTouchPriority(-188)
    self.waitLayer:setContentSize(G_VisibleSize)
    self.waitParent=CCDirector:sharedDirector():getRunningScene()
    CCDirector:sharedDirector():getRunningScene():addChild(self.waitLayer)
    
    if self.netWaitLayer~=nil then
        do return end
    end
    local function tmpFunc()
    
    end
    
    self.netWaitLayer=LuaCCSprite:createWithSpriteFrameName("BlackAlphaBg.png",tmpFunc)
    self.netWaitLayer:setOpacity(170)
    self.netWaitLayer:setAnchorPoint(ccp(0.5,0.5))
    self.netWaitLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
    self.netWaitLayer:setScale(50)
    self.netWaitLayer:setTouchPriority(-128)

    -- loading背景光圈
    local loadingBgSp
--[[
    if base.worldCupSwitch == 1 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupImages.plist")
        loadingBgSp = CCSprite:createWithSpriteFrameName("worldCup_loading2.png")
    end
--]]
    if loadingBgSp == nil then
        loadingBgSp = CCSprite:createWithSpriteFrameName("loading_circle.png")
    end
    loadingBgSp:setAnchorPoint(ccp(0.5,0.5))
    loadingBgSp:setScale(1/50)
    loadingBgSp:setPosition(ccp(self.netWaitLayer:getContentSize().width/2,self.netWaitLayer:getContentSize().height/2))
    self.netWaitLayer:addChild(loadingBgSp)
    -- 光圈一直转
    local rotate = CCRotateBy:create(0.5,90)
    local rotateForever = CCRepeatForever:create(rotate)
    loadingBgSp:runAction(rotateForever)

    local metalSp
    local repeatForever
--[[
    if base.worldCupSwitch == 1 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupImages.plist")
        metalSp=CCSprite:createWithSpriteFrameName("worldCup_loading1.png")
        local rotate = CCRotateBy:create(0.5,-90)
        repeatForever = CCRepeatForever:create(rotate)
    end
--]]
    if metalSp == nil then
        metalSp=CCSprite:createWithSpriteFrameName("loading1.png")
        local pzArr=CCArray:create()
        for kk=1,16 do
            local nameStr="loading"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        repeatForever=CCRepeatForever:create(animate)
    end
    metalSp:setAnchorPoint(ccp(0.5,0.5))
    metalSp:setScale(1/75)
    metalSp:setPosition(ccp(self.netWaitLayer:getContentSize().width/2,self.netWaitLayer:getContentSize().height/2))
    self.netWaitLayer:addChild(metalSp)
    
    if showAnim==nil or showAnim==true then
        metalSp:runAction(repeatForever)
    else
        --local waitLb=GetTTFLabel("请稍后...",30)
        local waitLb=GetTTFLabel(getlocal("showLoading"),30)
        waitLb:setColor(G_ColorYellowPro)
        waitLb:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2-90))

        self.waitLayer:addChild(waitLb,20)
    end
    self.waitParent=CCDirector:sharedDirector():getRunningScene()
    CCDirector:sharedDirector():getRunningScene():addChild(self.netWaitLayer,100)
end

function global:cancleLoginLoading()
    local curScene=CCDirector:sharedDirector():getRunningScene()
    if(self.waitParent~=curScene)then
        self.waitLayer=nil
        self.netWaitLayer=nil
        G_loadingIsShowing = false
        do return end
    end
    if self.waitLayer~=nil then
        self.waitLayer=tolua.cast(self.waitLayer,"CCNode")
        self.waitLayer:removeFromParentAndCleanup(true)
        self.waitLayer=nil
        -- 恢复标记，可以添加loading界面
        G_loadingIsShowing = false
    end
    if self.netWaitLayer~=nil then
        self.netWaitLayer=tolua.cast(self.netWaitLayer,"CCNode")
        self.netWaitLayer:removeFromParentAndCleanup(true)
        self.netWaitLayer=nil
        -- 恢复标记，可以添加loading界面
        G_loadingIsShowing = false
    end
end

-- 显示战斗力变化动画
-- 此方法已废弃，新方法是global2.lua内的G_showNumberChange()
-- function G_playPowerChange(oldPower,newPower)
--     if newPower>oldPower then
--         local oldpower=tonumber(oldPower)
--         local newpower=tonumber(newPower)
--         local function onShowPowerChange()
--             if smallDialog then
--                 smallDialog:showPowerChangeEffect(oldpower,newpower)
--             end
--         end
--         local callFunc=CCCallFunc:create(onShowPowerChange)
--         local delay=CCDelayTime:create(0.5)
--         local acArr=CCArray:create()
--         acArr:addObject(delay)
--         acArr:addObject(callFunc)
--         local seq=CCSequence:create(acArr)
--         sceneGame:runAction(seq)
--     end
-- end

function G_showChapterRewardDialog(layerNum)
    if checkPointVoApi then
        local function doGuide()
            if storyScene.storyDialog then
                local checkPointTab = storyScene.storyDialog:getCheckPointTab()
                if checkPointTab then
                    local storyMap = checkPointTab:getStoryMap()
                    if storyMap then
                        storyMap:showGuidePanel()
                    end
                end
            end
        end

        local function unlockAndShowReward()
            local function unlockNextCheckPoint(justResetData)
                if justResetData == nil then
                    justResetData = false--是否只是重置数据(若最后一个关卡有首次通关奖励并且奖励支持跳转，那么跳转之前要重置数据)
                end
                -- 提示解锁下一章关卡
                if checkPointVoApi:getShowUpdateTip()==true then
                    checkPointVoApi:setShowUpdateTip(false)
                    if justResetData == false then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("story_unlock_next",{getlocal(checkPointVoApi:getCfgBySid(checkPointVoApi:getUnlockNum()).description)}),30)
                    end
                end

                -- 提示 第一次通过关卡的奖励信息
                local chapterReward = checkPointVoApi:getPassChapterReward()
                if chapterReward~=nil then
                    -- 将奖励table置为空
                    checkPointVoApi:setPassChapterReward(nil)
                    local reward = FormatItem(chapterReward)
                    if reward and justResetData == false then
                        if base.storyOptimizeSwitch == 0 then
                            local content = {}
                            -- 整理奖励数据
                            for k,v in pairs(reward) do
                                table.insert(content,{award=v,point=0,index=v.index})
                            end
                            local particleS = nil
                            local function confirmHandler(index)
                                if index~=nil then
                                    do return end
                                end
                                if particleS then
                                    G_removeSmokeParticles(particleS)
                                end
                                doGuide()
                            end
                            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("pass_chapter_reward"),content,nil,true,layerNum,confirmHandler,true,true,nil,true)
                            particleS = G_playSmokeParticles(sceneGame,layerNum+1)
                        else
                            local function confirmHandler()
                                if particleS then
                                    G_removeSmokeParticles(particleS)
                                end
                                doGuide()
                            end

                            --前往下一章
                            local function gotoNext()
                                if particleS then
                                    G_removeSmokeParticles(particleS)
                                end
                                for k,v in pairs(base.commonDialogOpened_WeakTb) do
                                   if v and v.toNextCheckPoint then
                                      v:toNextCheckPoint() --前往关卡下一章
                                   end
                                end
                            end
                            smallDialog:showCheckPointPassReward(getlocal("story_checkPointReward"),getlocal("story_checkPointReward_getTip"),reward,{str=getlocal("story_stay"),callback=confirmHandler},{str=getlocal("story_gotoNext"),callback=gotoNext},layerNum)
                            particleS = G_playSmokeParticles(sceneGame,layerNum+1)
                        end 
                    end
                else
                    doGuide()      
                end
                checkPointVoApi:setPassFirstChapter(nil)
            end
            
            if base.storyOptimizeSwitch == 1 then
                local passReward,extratype = checkPointVoApi:getPassReward()
                -- print("~~~~~~~~~passReward: ", passReward, extratype)
                checkPointVoApi:setPassReward(nil)
                if passReward ~= nil and extratype and extratype > 0 and extratype < 6 then 
                    local reward = FormatItem(passReward)
                    checkPointVoApi:showGetReward(reward[1],extratype,layerNum,unlockNextCheckPoint)
                else
                    unlockNextCheckPoint()
                end
            else
                unlockNextCheckPoint()
            end
        end
        
        if base.storyGuidSwitch == 1 then
            local firstPassChapterId = checkPointVoApi:getPassFirstChapter()
            -- print("~~~~~~~~firstPassChapterId: ",firstPassChapterId)
            local checkPointCfg
            if firstPassChapterId then
                checkPointCfg = checkPointVoApi:getCfgBySid(firstPassChapterId)
            end
            local slotId
            if checkPointCfg and checkPointCfg.slottype and checkPointCfg.slotId then--玩家首次通关时触发剧情对话
                if type(checkPointCfg.slottype) == "number" and checkPointCfg.slottype == 2 then
                    slotId = checkPointCfg.slotId
                elseif type(checkPointCfg.slottype) == "table" then
                    for k,v in pairs(checkPointCfg.slottype) do
                        if v and v == 2 then
                            slotId = checkPointCfg.slotId[k]
                            break
                        end 
                    end
                end
            end
            -- print("~~~~~~~~slotId: ",slotId)
            if slotId and slotId > 0 then
                require "luascript/script/game/newguid/challengeGuideMgr"
                challengeGuideMgr:setCurStep(slotId,unlockAndShowReward,layerNum+1)
            else
                unlockAndShowReward()
            end
        else
            unlockAndShowReward()
        end
    end
end

-- 添加烟花效果  粒子特效
function G_playSmokeParticles(parentSp,layerNum)
    --存储所有粒子
    local particleS = {}
    local pX = nil
    local PY = nil
    for i=1,3 do
        pX = parentSp:getContentSize().width/2 + (i - 2) * 200
        PY = parentSp:getContentSize().height/2
        if i ~= 2 then
          PY = PY + 200
        end
        local p = CCParticleSystemQuad:create("public/SMOKE.plist")
        p.positionType = kCCPositionTypeFree
        p:setPosition(ccp(pX,PY))
        parentSp:addChild(p,layerNum)
        table.insert(particleS,p)
    end
    -- 返回粒子精灵，交给其他类维护
    return particleS
end

-- 移除粒子精灵
function G_removeSmokeParticles(particleS)
    if particleS then
        for k,v in pairs(particleS) do
            if v then
                v:removeFromParentAndCleanup(true)
                v = nil
                particleS[k]=nil
            end
        end
    end
end

--是否是压缩过图片的安装包
function G_isPressedPkg()
    local tmpTb={}
    tmpTb["action"]="isPressedPkg"
    local cjson=G_Json.encode(tmpTb)
    local ret=G_accessCPlusFunction(cjson)
    if ret=="1" then
        return true
    else
        return false
    end
end
function G_NoOpenPush()
    if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" then
        local tmpTb={}
        tmpTb["action"]="NoOpenPush"
        local cjson=G_Json.encode(tmpTb)
        local ret=G_accessCPlusFunction(cjson)
        if ret~=nil and ret=="1" then
            return false
        end
    end
    return true
end

-- 获取军团战保存的阵型 ：坦克和将领
function G_getAllianceWarFormation()
    local tank = {{},{},{},{},{},{}}
    local hero = {0,0,0,0,0,0}
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local isSaved = false
    local key = "alliance_war_formation_"..zoneId.."@"..uid
    local valueStr = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if valueStr and valueStr~="" then
        local arr=Split(valueStr,"@")
        if arr and arr[1] then
            if G_Json.decode(arr[1]) then
                tank=G_Json.decode(arr[1])
                local allTanks=G_clone(tankVoApi:getAllTanks())
                local troopsNum = playerVoApi:getTotalTroops()
                for k,v in pairs(tank) do
                    if v and v[1] and v[2] then
                        local tid=v[1]
                        local num=tonumber(v[2]) or 0
                        local canUseNum=0
                        if allTanks and allTanks[tid] then
                            canUseNum=allTanks[tid][1] or 0
                            canUseNum = canUseNum>troopsNum and troopsNum or canUseNum
                            if num>canUseNum then
                                tank[k][2]=canUseNum
                            end
                            if canUseNum==0 then
                                tank[k]={}
                            else
                                allTanks[tid][1]=allTanks[tid][1]-tank[k][2]
                            end
                        else
                            tank[k]={}
                        end
                    end
                end
                isSaved=true
            end
            if G_Json.decode(arr[2]) then
                hero=G_Json.decode(arr[2])
                for k,v in pairs(hero) do
                    if v then
                        if tostring(v)=="0" then
                            hero[k]=0
                        else
                            local atkHero=heroVoApi:allAtkHero()
                            for _,hid in pairs(atkHero) do
                                if v==hid then
                                    hero[k]=0
                                end
                            end
                        end
                    end
                end
                isSaved=true
            end
        end
    end
    return isSaved,tank,hero
end

-- 保存军团战阵型 ：坦克和将领
function G_setAllianceWarFormation(tankTb,heroTb)
    local tank={{},{},{},{},{},{}}
    local hero={0,0,0,0,0,0}
    if tankTb and SizeOfTable(tankTb)>0 then
        tank=tankTb
    end
    if heroTb and SizeOfTable(heroTb)>0 then
        hero=heroTb
    end
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local key = "alliance_war_formation_"..zoneId.."@"..uid
    local valueStr=G_Json.encode(tank).."@"..G_Json.encode(hero)
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
    -- 显示保存阵型成功
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceWar_saveFormationTip"),30)
end

-- 刷新数据时候，重新处理军团战阵型
function G_produceAllianceWarFormation()
    -- 获取军团战阵型，没存阵型则不处理
    local isSaved,tankTb,heroTb=G_getAllianceWarFormation()
    if isSaved then
        for k,v in pairs(tankTb) do
            tankVoApi:setTanksByType(4,k,v[1],v[2])
        end
        for k,v in pairs(heroTb) do 
            heroVoApi:setTroopsByPos(k,v,4)
        end
    end
    return isSaved
end

function G_checkAllianceWarFormationChanged()
    local tankTabNow=tankVoApi:getTanksTbByType(4)
    local heroTabNow = heroVoApi:getAllianceHeroList()
    local isSaved,tankTbSaved,tankHeroSaved = G_getAllianceWarFormation()
    -- 没有保存阵型的需要判断现在的阵型是为空
    if isSaved==false then
        for k,v in pairs(tankTabNow) do
            if v[1] and v[2]>0 then
                return true
            end
        end

        for k,v in pairs(heroTabNow) do
            if v ~= nil and v ~= 0 then
                return true
            end
        end
    end
    -- 对比现在的阵型和保存的阵型是否相同
    for k,v in pairs(tankTabNow) do
        if v[1]~=tankTbSaved[k][1] then
            return true
        end
        if v[2]~=tankTbSaved[k][2] then
            return true
        end
    end

    for k,v in pairs(heroTabNow) do
        if v~=tankHeroSaved[k] then
            return true
        end
    end
    return false
end

function G_checkTroopsChanged(type,layer,layerNum)
    local bRet = false
    if base.switchBoom==1 and base.boomTroops==1 then
        -- 判断带兵量是否变化
        if boomVoApi:checkTroopsChanged()==true then
            boomVoApi:setTroopsChanged(false)
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("boom_troops_changed"),nil,layerNum+5,nil,nil)
            G_troopsChangedRefresh(type,layer,layerNum)
            bRet = true
        end    
    end
    return bRet
end

-- 带兵量变化之后，重新部署舰队
function G_troopsChangedRefresh(type,layer,layerNum)

    if G_editLayer[type]~=nil then
        G_editLayer[type]:troopsChangedRefresh(type,layer,layerNum)
        do return end
    end

    -- 获取舰队
    local tankTb = tankVoApi:getTanksTbByType(type)

    for k,v in pairs(tankTb) do
        if v[1] and v[2] then
            if v[2]>playerVoApi:getTotalTroops(type) then
                v[2] = playerVoApi:getTotalTroops(type)
            end
        end
    end

    for k,v in pairs(tankTb) do
        local sp=layer:getChildByTag(k)
        if v[1] and v[2] and sp then
            tankVoApi:setTanksByType(type,k,v[1],v[2])
            G_addTouchSp(type,sp,v[1],v[2],layerNum,layer,1)
        end
    end

end

G_checkCodeKey="checkcodeNum"
G_lastMapscoutTime="lastmapscouttime"
-- 是否需要显示验证码
function G_isCheckCode()
    if base.isCheckCode==1 and base.isCheckCode2 == 0 then
        local checkcodeNum=0
        -- 先判断是否跨天
        local lastmapscouttime=CCUserDefault:sharedUserDefault():getIntegerForKey(G_lastMapscoutTime..playerVoApi:getUid())
        -- print("-----------dmj----------checkcodeNum:"..checkcodeNum.."   base.serverTime:"..base.serverTime.."   lastmapscouttime:"..lastmapscouttime)
        if lastmapscouttime>0 and G_isToday(lastmapscouttime)==false then
            -- 如果跨天了，计数器重置
            CCUserDefault:sharedUserDefault():setIntegerForKey(G_checkCodeKey..playerVoApi:getUid(),0)
            return false
        end
        checkcodeNum=CCUserDefault:sharedUserDefault():getIntegerForKey(G_checkCodeKey..playerVoApi:getUid())
        --每天扫矿次数达到 20 , 50 , 100 , 150 , 300 （每天就5次）
        if checkcodeNum==19 or checkcodeNum==49 or checkcodeNum==99 or checkcodeNum==149 or checkcodeNum==299 then    
        -- 下面是测试代码
        --if checkcodeNum == 1 or checkcodeNum == 3 or checkcodeNum == 5 or checkcodeNum == 7 or checkcodeNum == 9 then
            print("-------dmj=-------------checkcodeNum:"..checkcodeNum)
            return true
        end
    end
    return false
end
function G_getHasValue(tb,value)
    local hasValue=false
    if tb and SizeOfTable(tb)>0 and value then
        for k,v in pairs(tb) do
            if v and type(v)==type(value) and v==value then
                hasValue=true
            end
        end
    end
    return hasValue
end

--获取区域战buff的值
function G_getLocalWarBuffValue(buffId)
    if buffId and localWarCfg and localWarCfg.buff and localWarCfg.buff[buffId] then
        local cfg=localWarCfg.buff[buffId]
        return cfg.value
    end
    return 0
end


--发送聊天战报isDimensionalWar 是否是异元战场发送聊天信息
function G_sendReportChat(layerNum,content,report,battleReportType,landform, isDimensionalWar)
    --检测是否被禁言
    if chatVoApi:canChat(layerNum)==false then
        do return end
    end
    
    local playerLv=playerVoApi:getPlayerLevel()
    local timeInterval=playerCfg.chatLimitCfg[playerLv] or 0
    local diffTime=0
    if base.lastSendTime then
        diffTime=base.serverTime-base.lastSendTime
    end
    --[[
    if diffTime>0 and diffTime<timeInterval then
        --smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("time_limit_prompt",{timeInterval-diffTime}),30)
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+1)
        do return end
    end
    ]]
    local canSand
    if diffTime>=timeInterval then
        canSand=true
    end
    if canSand==nil or canSand==false then
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,layerNum+1)
        do return end
    end
    
    local sender=playerVoApi:getUid()
    local chatContent=content
    if chatContent==nil then
        chatContent=""
    end
    --如果有联盟，选择联盟还是世界；没有则世界发送到世界 1为世界
    if report and (SizeOfTable(report)>0 or isDimensionalWar == true)then--异元战场时有可能SizeOfTable(report)== 0
        local hasAlliance=allianceVoApi:isHasAlliance()
        local reportData={}
        reportData=report
        -- for k,v in pairs(report) do
        --     if k=="resource" then
        --         local resData={u={}}
        --         if v and SizeOfTable(v)>0 then
        --             for m,n in pairs(v) do
        --                 if resData.u[m]==nil then
        --                     resData.u[m]={}
        --                 end
        --                 resData.u[m][n.key]=n.num
        --             end
        --         end
        --         reportData[k]=resData
        --     elseif k=="award" then
        --         reportData[k]={}
        --         if report.report and report.report.r and type(report.report.r)=="table" then
        --             reportData[k]=report.report.r
        --         end
        --     elseif k=="lostShip" then
        --         local defLost={o={}}
        --         local attLost={o={}}
        --         local attTotal={o={}}
        --         local defTotal={o={}}
        --         if v and v.defenderLost then
        --             for m,n in pairs(v.defenderLost) do
        --                 if defLost.o[m]==nil then
        --                     defLost.o[m]={}
        --                 end
        --                 defLost.o[m][n.key]=n.num
        --             end
        --         end
        --         if v and v.attackerLost then
        --             for m,n in pairs(v.attackerLost) do
        --                 attLost.o[m]={}
        --                 if attLost.o[m]==nil then
        --                     attLost.o[m]={}
        --                 end
        --                 attLost.o[m][n.key]=n.num
        --             end
        --         end
        --         if v and v.attackerTotal then
        --             for m,n in pairs(v.attackerTotal) do
        --                 attTotal.o[m]={}
        --                 if attTotal.o[m]==nil then
        --                     attTotal.o[m]={}
        --                 end
        --                 attTotal.o[m][n.key]=n.num
        --             end
        --         end
        --         if v and v.defenderTotal then
        --             for m,n in pairs(v.defenderTotal) do
        --                 defTotal.o[m]={}
        --                 if defTotal.o[m]==nil then
        --                     defTotal.o[m]={}
        --                 end
        --                 defTotal.o[m][n.key]=n.num
        --             end
        --         end
        --         reportData[k]={}
        --         reportData[k]["defenderLost"]=defLost
        --         reportData[k]["attackerLost"]=attLost
        --         reportData[k]["attackerTotal"]=attTotal
        --         reportData[k]["defenderTotal"]=defTotal
        --     else
        --         reportData[k]=v
        --     end
        -- end
        if hasAlliance==false then
            base.lastSendTime=base.serverTime

            local senderName=playerVoApi:getPlayerName()
            -- local level=playerVoApi:getPlayerLevel()
            -- local rank=playerVoApi:getRank()
            -- local language=G_getCurChoseLanguage()
            -- local params={subType=1,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),report=reportData,ts=base.serverTime,vip=playerVoApi:getVipLevel(),language=language,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime(),landform=landform}
            local params = playerVoApi:getPlayerDataForChatMsg(1,2,chatContent)
            params["report"]=reportData
            params["landform"]=landform
            if battleReportType then
                params.brType=battleReportType
            end
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
        else
            local function sendReportHandle(tag,object)
                base.lastSendTime=base.serverTime
                local channelType=tag or 1
                
                local senderName=playerVoApi:getPlayerName()
                -- local level=playerVoApi:getPlayerLevel()
                -- local rank=playerVoApi:getRank()
                -- local allianceName
                -- local allianceRole
                -- if allianceVoApi:isHasAlliance() then
                --     local allianceVo=allianceVoApi:getSelfAlliance()
                --     allianceName=allianceVo.name
                --     allianceRole=allianceVo.role
                -- end
                -- local language=G_getCurChoseLanguage()
                -- local params={subType=channelType,contentType=2,message=chatContent,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),report=reportData,ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),language=language,wr=playerVoApi:getServerWarRank(),st=playerVoApi:getServerWarRankStartTime(),landform=landform}
                local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
                params["report"]=reportData
                params["landform"]=landform
                if battleReportType then
                    params.brType=battleReportType
                end
                local aid=playerVoApi:getPlayerAid()
                if channelType==1 then
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                elseif aid then
                    chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                end
            end
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
            allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum+1,sendReportHandle)
        end
    end
end


function G_weekDayStr(weekDay)
    return getlocal("week_day_"..weekDay)
end

function G_isKakao()
    if  G_curPlatName()=="9011001" or G_curPlatName()=="9011002" or G_curPlatName()=="9011003" or G_curPlatName()=="9011004" or G_curPlatName()=="9011005" or G_curPlatName()=="9011006" then
        return true
    else
        return false
    end
end

function G_isJapan()
    if  false or G_curPlatName()=="9007012" or G_curPlatName()=="9007013" or G_curPlatName()=="9007015" or G_curPlatName()=="9007017" or G_curPlatName()=="9007001" or G_curPlatName()=="9007002" or G_curPlatName()=="9007006" or G_curPlatName()=="9007008" or G_curPlatName()=="9007010" or G_curPlatName()=="9007019" or G_curPlatName()=="9007021" or G_curPlatName()=="9007023" then
        return true
    else
        return false
    end
end

function G_isArab()
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        return true
    else
        return false
    end
end
-- 获取当前平台表情总数量
function G_getChatLookCount(chatLookStr)
    local num = 0
    local vipLookCfg = chatVoApi:getChatLookCfg()
    num = vipLookCfg[#vipLookCfg].idxRange[2]
    return num
end

-- 检查当前VIP级别是否符合表情需求
function G_checkVipLevelForLook()

    local flag = false
    local vipLookCfg = chatVoApi:getChatLookCfg()
    local resultTb = {}
    -- 检查每一级的配置
    for k,v in pairs(vipLookCfg) do
        if v.unlockType[1] == 2 then -- 军装形象表情
            for i = v.idxRange[1], v.idxRange[2], 1 do
                local isUnlock = chatVoApi:checkEmojiUnlockState(i)
                if isUnlock == false then
                    table.insert(resultTb,i)
                end
            end
        else
            if chatVoApi:checkEmojiUnlockState(nil, k) == false then
                for i = v.idxRange[1], v.idxRange[2], 1 do
                    table.insert(resultTb,i)
                end
            end
        end
    end
    return resultTb
end

-- 获取表情需要的VIP等级
function G_getVipLevelForLook(lookIndex)
    -- 使用此表情需要的VIP等级
    local lookNeedVip = 0
    local vipLookCfg = chatVoApi:getChatLookCfg()
    local type = chatVoApi:getEmojiType(lookIndex)
    -- 检查每一级的配置
    if vipLookCfg[type] and vipLookCfg[type].unlockType[1] == 1 then
        lookNeedVip = vipLookCfg[type].unlockType[2]
    end
    return lookNeedVip
end

-- 发送聊天信息时检查文字是否包含vip表情
function G_checkChatMsgForChatLook(msg)
    -- local msgarr=CCArray:create()
    if msg==nil then
        return -1
    end
    local bqtb={}
    
    local chatLookCount = G_getChatLookCount()
    -- 获取当前vip等级可用表情的最大索引 第一返回值无用，参数任意
    local resultTb = G_checkVipLevelForLook(1)
    -- 判断当前vip等级不可用的表情即可
    for k, v in pairs(resultTb) do
        bqtb["#"..getlocal("chat_look_name_"..v).."#"] = v
    end
    -- 检测标记,-1则通过检车，大于-1则不通过
    local checkFlag = -1
    -- 检测到无权限表情
    local chatLookStr = nil
    local tb={msg}
    for kk,vv in pairs(bqtb) do
        for k,v in pairs(tb) do
            local sidx=string.find(v,kk)
            if sidx~=nil then
                -- 存储表情index
                checkFlag = vv
                -- 存储表情的key
                chatLookStr = kk
                do break end
            end
        end
    end
    return checkFlag,chatLookStr
end

-- 移除字符串第一个和最后一个字符
function RemoveFirstAndLastChar(str)
    return string.sub(str,2,-2)
end

-- 不带背景的资源和异星资源图标
function G_getNoBgResIcon(item)
    local resIcon
    if item and item.key and item.type then
        if item.type=="u" then
            if item.key=="r1" then
                resIcon=CCSprite:createWithSpriteFrameName("IconCopper.png")
            elseif item.key=="r2" then
                resIcon=CCSprite:createWithSpriteFrameName("IconOil.png")
            elseif item.key=="r3" then
                resIcon=CCSprite:createWithSpriteFrameName("IconIron.png")
            elseif item.key=="r4" then
                resIcon=CCSprite:createWithSpriteFrameName("IconOre.png")
            elseif item.key=="r6" then
                resIcon=CCSprite:createWithSpriteFrameName("aD_r6.png")
            elseif item.key=="r7" then
                resIcon=CCSprite:createWithSpriteFrameName("aD_r7.png")
            elseif item.key=="gold" then
                resIcon=CCSprite:createWithSpriteFrameName("IconCrystal-.png")
            elseif item.key=="gems" or item.key=="gem" then
                resIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
            end
            resIcon:setScale(1.2)
        elseif item.type=="r" then
            local resId=RemoveFirstChar(item.key)
            local pic="alien_mines"..resId.."_"..resId..".png"
            resIcon=CCSprite:createWithSpriteFrameName(pic)
            resIcon:setScale(0.5)
        end
    end
    return resIcon
end
--保存阵型按钮
function G_getFormationBtn(parent,layerNum,isShowTank,tankType,callback,pos,priority,scale)
    local function formationHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local soldiersLbNum = tolua.cast(parent:getChildByTag(414),"CCLabelTTF")
        if soldiersLbNum ~=nil then
            soldiersLbNum:setString("+"..playerVoApi:getExtraTroopsNum())
        end
        local function readCallback()
            if callback then
                callback()
            end
        end
        smallDialog:showFormationDialog("PanelHeaderPopup.png",CCSizeMake(550,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,layerNum+1,getlocal("save_formation"),readCallback,tankType,isShowTank,parent)
    end
    local formationItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,formationHandler,nil,getlocal("formation"),G_troopsFSize)
    if scale then
        formationItem:setScale(scale)
    end
    local formationMenu=CCMenu:createWithItem(formationItem)
    formationMenu:setPosition(ccp(120,G_troopsBtnY))
    if pos then
        formationMenu:setPosition(pos)
    end
    formationMenu:setTouchPriority((-(layerNum-1)*20-6))
    if priority then
        formationMenu:setTouchPriority(priority)
    end
    parent:addChild(formationMenu)
    return formationMenu
end

function G_isShowRichLabel()
    do return true end
    --阿拉伯不支持多语言，海外文字会单词中间换行
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        return false
    end
    if LuaRichText~=nil then
        return true
    end
    return false
end

function G_getRichTextLabel_view(size,content,textSize)
    local cellHeight
    if cellHeight==nil then
        if content and type(content)=="table" then
            cellHeight=0
            for k,v in pairs(content) do
                local descLb1=GetTTFLabelWrap(v,textSize,CCSizeMake(size.width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                cellHeight=cellHeight+descLb1:getContentSize().height+5
            end
            cellHeight=cellHeight+30
        else
            local descLb1=GetTTFLabelWrap(content,textSize,CCSizeMake(size.width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            cellHeight=descLb1:getContentSize().height+30
        end
    end
    local descLb
    local function eventHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize
            tmpSize=CCSizeMake(size.width,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local posYTab={}
            local heiTab={}
            
            if content and type(content)=="table" then
                for k,v in pairs(content) do
                    local tempLb=G_getRichTextLabel(v,nil,textSize,size.width,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,0,true)
                    table.insert(heiTab,tempLb:getContentSize().height)
                end
            end

            local posY=cellHeight-5
            local kCCVerticalTextAlignment=kCCVerticalTextAlignmentCenter
            if cellHeight<size.height then
                if heiTab and SizeOfTable(heiTab)>0 then
                    local py
                    for k,v in pairs(heiTab) do
                        if py==nil then
                            py=size.height/2+(cellHeight-30-5)/2-v/2
                        else
                            py=py-v/2-5
                        end
                        table.insert(posYTab,py)
                        py=py-v/2
                    end
                end
                cellHeight=size.height
            elseif cellHeight>size.height then
                kCCVerticalTextAlignment=kCCVerticalTextAlignmentTop
                if heiTab and SizeOfTable(heiTab)>0 then
                    local py
                    for k,v in pairs(heiTab) do
                        if py==nil then
                            py=posY
                        else
                            -- py=py-v-5
                        end
                        table.insert(posYTab,py)
                        py=py-v-5
                    end
                end
            end
            if content and type(content)=="table" then
                for k,v in pairs(content) do
                    local descLb3=G_getRichTextLabel(v,nil,textSize,size.width,kCCTextAlignmentLeft,kCCVerticalTextAlignment,0,true)
                    descLb3:setAnchorPoint(ccp(0,1))
                    if posYTab and posYTab[k] then
                        posY=posYTab[k]
                    end
                    descLb3:setPosition(ccp(0,posY))
                    cell:addChild(descLb3,2)
                    
                end
            else
                descLb=G_getRichTextLabel(content,nil,textSize,size.width,kCCTextAlignmentLeft,kCCVerticalTextAlignment,0,true)
                descLb:setAnchorPoint(ccp(0,1))
                descLb:setPosition(ccp(0,posY))
                cell:addChild(descLb,2)
                
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then

        end
    end

    local function callBack(...)
        return eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,size,nil)
    return tv,descLb
end

-- hSpace：无用字段不可删，因为底层不支持，为了与坦克同步才留下
-- isUseRich:是否使用富文本(文字中间变色，文字中间插图)
function G_getRichTextLabel(str,colorTab,fontSize,fontWidth,kAlignment,vAlignment,hSpace,isUseRich)
    local label
    local lbHeight=0
    if G_isShowRichLabel()==true and isUseRich==true then
        label=LuaRichText:create()
        label:setTextWidth(fontWidth)
        local msgarr,colorarr=G_formatRichMsg(str,colorTab)
        if kAlignment==nil then
            kAlignment=kCCTextAlignmentLeft
        end
        label:setString(msgarr,colorarr)
        lbHeight=label:getRichTextHeight()
    else
        str=string.gsub(str,"<rayimg>","")
        if string.find(str,"<raycolor>")~=nil then
            str=string.gsub(str,"<raycolor>","")
            local delStr = ""
            -- 移除所有颜色字段
            for k,v in pairs(G_RichColorTb) do
                delStr = "<color"..k..">"
                --print("delStr",delStr)
                str=string.gsub(str,delStr,"")
                --print("str",str)
            end
        end
        label=GetTTFLabelWrap(str,fontSize,CCSizeMake(fontWidth, 0),kAlignment,vAlignment)
        lbHeight=label:getContentSize().height
    end
    return label,lbHeight
end

function G_formatRichMsg(msgStr,colorTb)
    local msgarr=CCArray:create()
    local colorarr=CCArray:create()
    if msgStr and msgStr~="" then
        local arrTb=Split(msgStr,"<raycolor>")
        if arrTb and SizeOfTable(arrTb)>0 then
            for k,v in pairs(arrTb) do
                if v then
                    if string.find(v,".png")~=nil then
                        v="<rayimg>"..v
                    end
                    local color=nil
                    if colorTb and type(colorTb)=="table" then
                        color=colorTb[k]
                    end
                    if color==nil then
                        -- 标记颜色字段 
                        if string.sub(v,1,6)=="<color" then
                            -- 截取颜色字段
                            local colorStr=string.sub(v,7)
                            -- 颜色字段结束符index
                            local endIdx = string.find(v,">")
                            if (endIdx-1)>1 then
                                colorStr = string.sub(v,7,(endIdx-1))
                                color = G_RichColorTb[colorStr]
                            end
                            v = string.sub(v,(endIdx+1))
                        end
                        if color==nil then
                            color=G_ColorWhite 
                        end
                    end
                    msgarr:addObject(CCString:create(v))
                    local luaobj=LuaObject:create()
                    luaobj:setColor(color)
                    colorarr:addObject(luaobj)
                end
            end
        else
            msgarr:addObject(CCString:create(msgStr))
            local color=nil
            if colorTb and type(color)=="table" then
                color=colorTb[1]
            end
            if color==nil then
                color=G_ColorWhite
            end
            local luaobj=LuaObject:create()
            luaobj:setColor(color)
            colorarr:addObject(luaobj)
        end
    end
    return msgarr,colorarr
end

function G_getChatEncrypt(st1,uid1,zid1)

    local tmpTb={}
    tmpTb["action"]="chatEncrypt"
    tmpTb["parms"]={}
    tmpTb["parms"]["st"]=tostring(st1)
    tmpTb["parms"]["uid"]=tostring(uid1)
    tmpTb["parms"]["zoneid"]=tostring(zid1)
    local cjson=G_Json.encode(tmpTb)
    local str =G_accessCPlusFunction(cjson)


   --[[ local tmpTb={}
    tmpTb["action"]="number2String"
    tmpTb["parms"]={}
    tmpTb["parms"]["stype"]="1"
    local cjson=G_Json.encode(tmpTb)
    local str =G_accessCPlusFunction(cjson)
	--]]


    return str

end

function AddChildColorLab(startX, startY, parent, strList, colorList, sizeList)
    local len = SizeOfTable(strList)
    local lbList = {}
    for i=1,len do
        local lab=GetTTFLabel(strList[i],sizeList[i])
        lab:setAnchorPoint(ccp(0,1))
        lab:setColor(colorList[i])
        parent:addChild(lab)

        if i==1 then
            lab:setPosition(ccp(startX,startY))
        else
            local sx = lbList[i-1]:getPositionX() + lbList[i-1]:getContentSize().width
            lab:setPosition(ccp(sx, startY))
        end
        table.insert(lbList, lab)
    end
end

function AddChildColorLab2(startX, centerY, parent, strList, colorList, sizeList)
    local len = SizeOfTable(strList)
    local lbList = {}
    for i=1,len do
        local lab=GetTTFLabel(strList[i],sizeList[i])
        lab:setAnchorPoint(ccp(0,0.5))
        lab:setColor(colorList[i])
        parent:addChild(lab)

        if i==1 then
            lab:setPosition(ccp(startX,centerY))
        else
            local sx = lbList[i-1]:getPositionX() + lbList[i-1]:getContentSize().width
            lab:setPosition(ccp(sx, centerY))
        end
        table.insert(lbList, lab)
    end
end

function G_urlEncode(input)
    local function urlencodechar(char)
        return "%" .. string.format("%02X", string.byte(char))
    end
    -- convert line endings
    input = string.gsub(tostring(input), "\n", "\r\n")
    --escape all characters but alphanumeric, '.' and '-'
    input = string.gsub(input, "([^%w%.%- ])", urlencodechar)
    --convert spaces to "+" symbols
    return string.gsub(input, " ", "+")

end

function G_urlEncode2(s)
    s = string.gsub(s, "([^%w%.%- ])", function(c) return string.format("%%%02X", string.byte(c)) end)
    return string.gsub(s, " ", "+")
end

--调用方式  message=string.gsub(message, '&#(%d+);', G_toUTF8) 
function G_toUTF8(s)  
    local char = string.char  
    local n,c=tonumber(s)  
    if n<0x80 then                     --1 byte  
        return char(n)  
    elseif n<0x800 then                 --2 byte  
        c,n = num2char(n,1)  
        return table.concat({char(n+0xc0) , c})  
    elseif n<0x10000 then               --3 byte  
        c,n = num2char(n,2)  
        return table.concat({char(n+0xe0),c})  
    elseif n<0x200000 then              --4 byte  
        c,n = num2char(n,3)  
        return table.concat({char(n+0xf0) , c})  
    elseif n<0x4000000 then             --5 byte  
        c,n = num2char(n,4)  
        return table.concat({char(n+0xf8) , c})  
    else                                --6 byte  
        c,n = num2char(n,5)  
        return table.concat({char(n+0xfc) , c})  
    end  
end  

-- currentNum 当前值  taskTb：任务值table  
-- return 当前进度条的百分比
function G_getPercentage(currentNum,taskTb)
    local alreadyCost = currentNum
    local cost = taskTb
    local numDuan = SizeOfTable(cost)
    local per = 0
    if numDuan==0 then
        numDuan=5
    end
    local everyPer = 100/numDuan

    local per = 0

    local diDuan=0 
    for i=1,numDuan do
        if alreadyCost<=cost[i] then
            diDuan=i
            break
        end
    end

    if alreadyCost>=cost[numDuan] then
        per=100
    elseif diDuan==1 then
        per=alreadyCost/cost[1]/numDuan*100
    else
        per = (diDuan-1)*everyPer+(alreadyCost-cost[diDuan-1])/(cost[diDuan]-cost[diDuan-1])/numDuan*100
    end
    return per
end

-- i 里的信息
function G_addMenuInfo(parent,layerNum,pos,tabStr,colorTab,scale,isRich)
    local function touchInfo()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,colorTab,nil,nil,isRich)
        sceneGame:addChild(dialog,layerNum+1)
    end
    local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touchInfo,11,nil,nil)
    if scale then
        menuItem:setScale(scale)
    end
    local menu = CCMenu:createWithItem(menuItem)
    menu:setPosition(pos)
    menu:setTouchPriority(-(layerNum-1)*20-4)
    parent:addChild(menu,3)
end

function G_getTabPicName(tType)

    local picName
    local picNameDown
    if tType==1 then

        picName = "tabBtnBig.png"
        picNameDown = "tabBtnBig_Selected.png"
        if base.newMainUi==1 then
            picName = "newUI_tabBtnBig.png"
            picNameDown = "newUI_tabBtnBig_Selected.png"
        end

    elseif tType==2 then

        picName = "tabBtnSmall.png"
        picNameDown = "tabBtnSmall_Selected.png"
        if base.newMainUi==1 then
            picName = "newUI_tabBtnSmall.png"
            picNameDown = "newUI_tabBtnSmall_Selected.png"
        end
    elseif tType==4 then

        picName = "worldCup_tab1.png"
        picNameDown = "worldCup_tab2.png"

    else

        picName = "RankBtnTab.png"
        picNameDown = "RankBtnTab_Down.png"
        if base.newMainUi==1 then
            picName = "newUI_RankBtnTab.png"
            picNameDown = "newUI_RankBtnTab_Down.png"
        end

    end
    
    return picName,picNameDown
end
-- 解析propCfg
function G_rewardFromPropCfg(key,sort)
    local cfg = propCfg[key]
    local reward={}
    -- 使用可选择获得道具
    if cfg.mutiSelect then
        local allPropData = FormatItem(cfg.mutiSelect, nil, true) -- 格式化所有道具
        local tIndex = 1
        for k,v in pairs(allPropData) do
            table.insert(reward,{name=v.name,num=v.num,pic=v.pic,desc=v.desc,id=v.id,type=v.type,index=tIndex,key=v.key,eType=v.eType,equipId=v.equipId,iconbg=v.bgname or v.iconbg,descParam=v.descParam or {}})
            tIndex = tIndex + 1
        end
    end
    -- 使用获得道具
    if cfg.useGetProp then
        for k,v in pairs(cfg.useGetProp) do
            local key=v[1]
            local num=v[2]
            local type="p"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- 使用获得资源
    if cfg.useGetResource then
        for k,v in pairs(cfg.useGetResource) do
            local key=k
            local num=v
            local type="u"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- 使用获得配件
    if cfg.useGetAccessory then
        for k,v in pairs(cfg.useGetAccessory) do
            local key=k
            local num=v
            local type="e"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    --  使用获得配件碎片
    if cfg.useGetFragment then
        for k,v in pairs(cfg.useGetFragment) do
            local key=k
            local num=v
            local type="e"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    --  使用获得部队
    if cfg.useGetTroops then
        for k,v in pairs(cfg.useGetTroops) do
            local key=k
            local num=v
            local type="o"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    --  使用获得配件道具
    if cfg.useGetAccessoryProp then
        for k,v in pairs(cfg.useGetAccessoryProp) do
            local key=k
            local num=v
            local type="e"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetHeroPoint 使用获得将领经验点数
    if cfg.useGetHeroPoint then -- 不处理
    end
    -- useGetHero 使用获得将领
    if cfg.useGetHero then
        for k,v in pairs(cfg.useGetHero) do
            local key=k
            local num=v
            local type="h"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetAlienRes 使用获得异星科技资源
    if cfg.useGetAlienRes then
        for k,v in pairs(cfg.useGetAlienRes) do
            local key=k
            local num=v
            local type="r"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetBadge 使用获得徽章
    if cfg.useGetBadge then
        for k,v in pairs(cfg.useGetBadge) do
            local key=k
            local num=v
            local type="badge"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetTitle 使用获得称号
    if cfg.useGetTitle then -- 不处理
    end
    -- usegetHead 使用获得头像
    if cfg.useGetHead then -- 不处理
    end
    -- useGetWeapon 使用获得超级武器相关
    if cfg.useGetWeapon then -- 不处理
    end
    -- useGetWeaponRes 使用获得超级武器相关
    if cfg.useGetWeaponRes then
        for k,v in pairs(cfg.useGetWeaponRes) do
            local key=k
            local num=v
            local type="w"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetUserarenaRes
    if cfg.useGetUserarenaRes then
        for k,v in pairs(cfg.useGetUserarenaRes) do
            local key=k
            local num=v
            local type="m"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetExpeditionRes
    if cfg.useGetExpeditionRes then
        for k,v in pairs(cfg.useGetExpeditionRes) do
            local key=k
            local num=v
            local type="n"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    -- useGetEquipRes
    if cfg.useGetEquipRes then
        for k,v in pairs(cfg.useGetEquipRes) do
            local key=k
            local num=v
            local type="f"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end

    if cfg.useGetPool then
        -- useGetPoolActive：若activeId中活动为开启状态，则读取此字段奖池内容；若活动为关闭状态，则读取原useGetPool字段
        -- activeId：表示对应活动道具所属的活动id
        local acVo
        local poolCfg = cfg.useGetPool[3]
        if cfg.activeId ~= nil then -- 活动开着呢
            acVo = activityVoApi:getActivityVo(cfg.activeId)
        end
        if acVo and activityVoApi:isStart(acVo)==true then
            poolCfg = cfg.useGetPoolActive[3]      
        end
        for k,v in pairs(poolCfg) do
            local arr=Split(v[1],"_")
            local key=arr[2]
            local num=v[2]
            local type
            if arr[1]=="props" then
                type="p"
            elseif arr[1]=="accessory" then
                type="e"
            elseif arr[1]=="troops" then
                type="o"
            elseif arr[1]=="userinfo" then
                type="u"
            elseif arr[1]=="hero" then
                type="h"
            elseif arr[1]=="alien" then
                type="r"
            elseif arr[1]=="weapon" then
                type="w"
            elseif arr[1]=="equip" then
                type="f"
            elseif arr[1]=="userarena" then
                type="m"
            elseif arr[1]=="userexpedition" then
                type="n"
            elseif arr[1]=="sequip" then
                type="se2"
            elseif arr[1]=="aweapon" then
                type="aw"
            elseif arr[1]=="armor" then
                type="am"
            elseif arr[1]=="ajewel" then
                type="aj"
            elseif arr[1]=="plane" then
                type="pl"
            elseif arr[1]=="tender" then
                type="ten"
            elseif arr[1]=="badge" then
                type="badge"
            elseif arr[1]=="alienArms" then
                type="alienArms"
            elseif arr[1]=="com" then
                type="tac"
            elseif arr[1]=="boatrace" then
                type="boatrace"
            elseif arr[1]=="boatskin" then
                type="boatskin"
            elseif arr[1]=="wardirect" then
                type="wardirect"
            elseif arr[1]=="ajewel" then
                type="aj"
            elseif arr[1]=="overload" then
                type="overload"
            elseif arr[1]=="adjutant" then
                type="adj"
            elseif arr[1]=="aitroops" then
                type="at"
            elseif arr[1]=="minister" then
                type="minister"
            elseif arr[1]=="elite" then
                type="elite"
            elseif arr[1]=="armyUniform" then
                type="aum"
            elseif arr[1]=="airship" then
                type="airs"
            elseif arr[1]=="fhj" then
                type="fhj"
            elseif arr[1]=="active" then
                key=arr[3]
                type=arr[2]
            elseif arr[1]=="lzjs" then
                type="lzjs"
            elseif arr[1]=="tenderTech" then
                type="tenderTech"
            elseif arr[1]=="jszlg" then
                type="jszlg"
            elseif arr[1]=="dormitory" then
                type="dmt"
            elseif arr[1]=="airs" then
                type="airs"
            elseif arr[1]=="mecha" then
                type="mecha"
            elseif arr[1]=="fqdzz" then
                type="fqdzz"
                key="fqdzz_"..arr[2]
            elseif arr[1]=="warTech" then
                type="warTech"
            elseif arr[1]=="crazytank" then
                type="crazytank"
            elseif arr[1]=="dockrefit" then
                type="drt"
            elseif arr[1]=="wsjkh" then
                type="wsjkh"
                key="wsjkh_"..key
            elseif arr[1]=="lhlj" then
                type="lhlj"
            elseif arr[1]=="shiparc" then
                type="shiparc" 
                elseif arr[1]=="relic" then
                type="relic" 
            elseif arr[1]=="zjdmx" then
                type="zjdmx"
            elseif arr[1]=="shipFormation" then
                type="shipFormation"
            end
            local name,pic,desc,id,index,eType,equipId,bgname,mpic,descParam=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname,descParam=descParam})
        end
    end

    if cfg.useGetArmor then
        for k,v in pairs(cfg.useGetArmor) do
            local key=k
            local num=v
            local type="am"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,bgname=bgname})
        end
    end

    if cfg.protectReward then
        for k,v in pairs(cfg.protectReward[3]) do
            if v[1] == "specialPool" then
                if cfg.specialPool then
                    for ks,vs in pairs(cfg.specialPool[3]) do
                        local arr=Split(vs[1],"_")
                        local key=arr[2]
                        local num=vs[2]
                        local type
                        if arr[1]=="props" then
                            type="p"
                        elseif arr[1]=="accessory" then
                            type="e"
                        elseif arr[1]=="troops" then
                            type="o"
                        elseif arr[1]=="userinfo" then
                            type="u"
                        elseif arr[1]=="hero" then
                            type="h"
                        elseif arr[1]=="alien" then
                            type="r"
                        elseif arr[1]=="weapon" then
                            type="w"
                        elseif arr[1]=="equip" then
                            type="f"
                        elseif arr[1]=="userarena" then
                            type="m"
                        elseif arr[1]=="userexpedition" then
                            type="n"
                        elseif arr[1]=="sequip" then
                            type="se2"
                        elseif arr[1]=="aweapon" then
                            type="aw"
                        elseif arr[1]=="tender" then
                            type="ten"
                        elseif arr[1]=="alienArms" then
                            type="alienArms"
                        elseif arr[1]=="com" then
                            type="tac"
                        elseif arr[1]=="boatrace" then
                            type="boatrace"
                        elseif arr[1]=="boatskin" then
                            type="boatskin"
                        elseif arr[1]=="adjutant" then
                            type="adj"
                        end
                        local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
                        table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
                    end
                end
            else
                local arr=Split(v[1],"_")
                local key=arr[2]
                local num=v[2]
                local type
                if arr[1]=="props" then
                    type="p"
                elseif arr[1]=="accessory" then
                    type="e"
                elseif arr[1]=="troops" then
                    type="o"
                elseif arr[1]=="userinfo" then
                    type="u"
                elseif arr[1]=="hero" then
                    type="h"
                elseif arr[1]=="alien" then
                    type="r"
                elseif arr[1]=="weapon" then
                    type="w"
                elseif arr[1]=="equip" then
                    type="f"
                elseif arr[1]=="userarena" then
                    type="m"
                elseif arr[1]=="userexpedition" then
                    type="n"
                elseif arr[1]=="sequip" then
                    type="se2"
                elseif arr[1]=="aweapon" then
                    type="aw"
                elseif arr[1]=="tender" then
                    type="ten"
                elseif arr[1]=="alienArms" then
                    type="alienArms"
                elseif arr[1]=="com" then
                    type="tac"
                elseif arr[1]=="boatrace" then
                    type="boatrace"
                elseif arr[1]=="boatskin" then
                    type="boatskin"
                elseif arr[1]=="adjutant" then
                    type="adj"
                end
                local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
                table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
            end
        end
    end
    if cfg.useGetPlaneSkill then
        for k,v in pairs(cfg.useGetPlaneSkill) do
            local key=k
            local num=v
            local type="pl"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,bgname=bgname})
        end
    end
    if cfg.useGetTender then
        for k,v in pairs(cfg.useGetTender) do
            local key=k
            local num=v
            local type="ten"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    if cfg.useGetAlienArms then
        for k,v in pairs(cfg.useGetAlienArms) do
            local key=k
            local num=v
            local type="alienArms"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    if cfg.useGetBoatSkin then
        for k,v in pairs(cfg.useGetBoatSkin.b) do
            local len = string.len(k)
            local key=string.sub(k,len-2)
            local num=v
            local type="boatskin"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end
    if cfg.useGetSoul then
        require "luascript/script/config/gameconfig/mrthlbCfg"
        -- reward=FormatItem(cfg.useGetSoul,nil,true)
        -- table.insert(reward,FormatItem(mrthlbCfg.cfg1.showPool,nil,true))
        reward=FormatItem(cfg.useGetSoul,nil,true)
        for k, v in pairs(FormatItem(mrthlbCfg.cfg1.showPool,nil,true)) do
            table.insert(reward,v)
        end
    end

    if cfg.useGetryml then -- 使用获得荣耀密令道具
        for k,v in pairs(cfg.useGetryml) do
            local arr=Split(v[1],"_")
            local key=arr[2]
            local num=v[2]
            local type="ryml"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end

    if cfg.useGetNhscProp then -- 使用过后获得年货商船订货单
        for k,v in pairs(cfg.useGetNhscProp) do
            local key=v[1]
            local num=v[2]
            local type="nhsc"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end

    if cfg.useGetUniformPool then
        for k,v in pairs(cfg.useGetUniformPool[3]) do
            local arr=Split(v[1],"_")
            local key=arr[2]
            local num=v[2]
            local type="aum"
            local name,pic,desc,id,index,eType,equipId,bgname=getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end

    if cfg.useGetPlaneProp then
        for k,v in pairs(cfg.useGetPlaneProp) do
            local key = k
            local type = "overload"
            local num = v
            local name,pic,desc,id,index,eType,equipId,bgname = getItem(key,type)
            table.insert(reward,{name=name,num=num,pic=pic,desc=desc,id=id,type=type,index=index,key=key,eType=eType,equipId=equipId,iconbg=bgname})
        end
    end

    if sort then
        local sortFunc = function(a,b)
            if a.index and b.index then
                local aIdx = tonumber(a.index) or 0
                local bIdx = tonumber(b.index) or 0
                return aIdx < bIdx
            end
            return false
        end
        table.sort(reward,sortFunc)
    end
    return reward
end


--专门为阿拉伯谷歌登陆用
function G_getIsLoginGoole(str)
    print("str===",str)
    local reTb = G_Json.decode(str)

    local isGoogleConnected  = reTb.isGoogleConnected
    if isGoogleConnected and isGoogleConnected~="" then
        G_isLoginGoole=isGoogleConnected
        if isGoogleConnected=="1"  then
            G_googleSendLeaderboard(playerVoApi:getPlayerLevel())
        end
    end

--[[   if isGoogleConnected then
        local dataKey=G_local_Google_login..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
        CCUserDefault:sharedUserDefault():setStringForKey(dataKey,isGoogleConnected)
        CCUserDefault:sharedUserDefault():flush()
    end
--]]
    if G_isNeedLoginGooleF5 then
        G_isNeedLoginGooleF5:refresh()
    end
end


function G_isSendAchievementToGoogleNew()

    if G_curPlatName()=="0" or (G_curPlatName()=="9013002" and G_Version>5) then
        return true
    end

    return false
end
--google登录
function G_googlelogin()
  deviceHelper:luaPrint("googlelogin")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="googleLogin"
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end

--google登出
function G_googlelogout()
  deviceHelper:luaPrint("googleLogout")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="googleLogout"
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end

--显示成就界面
function G_googleShowAchievement()
  deviceHelper:luaPrint("showAchievement")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="showAchievement"
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end
--显示排行榜界面
function G_googleShowLeaderboard()
  deviceHelper:luaPrint("showLeaderboard")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="showLeaderboard"
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end

--检查google账号是否登录,sdk处理结果
function G_googleCheckIfGoogleLogin()
  deviceHelper:luaPrint("checkGoogleLogin")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="checkGoogleLogin"
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end

--传成就系统的key
function G_googleSendAchievementKey(key)
  deviceHelper:luaPrint("sendAchievementKey")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="sendAchievementKey"
  tmpTb["parms"]["achievementKey"]=tostring(key)
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end

--传排行版系统的key和value
function G_googleSendLeaderboard(value)
  deviceHelper:luaPrint("sendLeaderboardValue")
  local tmpTb={}
  tmpTb["action"]="customAction"
  tmpTb["parms"]={}
  tmpTb["parms"]["todo"]="sendLeaderboardValue"
  tmpTb["parms"]["leaderboardKey"]="CgkIxrz1vrgYEAIQEg"--固定值，合作方提供
  tmpTb["parms"]["leaderboardValue"]=tonumber(value)--int类型
  local cjson=G_Json.encode(tmpTb)
  G_accessCPlusFunction(cjson) 
end

function G_updatePlayerEnergyMax()
    if base.upperEnergyLimit == 0 then
        do return end
    end
    local maxEnergy = 30--初始是30
    local buildVo=buildingVoApi:getBuildingVoByBtype(7)[1]
    if buildVo and buildVo.level then
        --当玩家主城等级分别在15/19/23/27级时,体力上限各增加5点,max为50点
        local cfg = {15,19,23,27}
        for i=1,SizeOfTable(cfg) do
            if buildVo.level > cfg[i] then
                maxEnergy = maxEnergy + 5
            elseif buildVo.level == cfg[i] and buildVo.status == 1 then
                maxEnergy = maxEnergy + 5
            end
        end
    end
    if maxEnergy > 50 then
        maxEnergy = 50
    end
    if maxEnergy ~= G_playerEnergyMax then
        G_playerEnergyMax = maxEnergy
        print("~~~~更新能量值上限：", maxEnergy)
        eventDispatcher:dispatchEvent("playerEnergyMax.changed",nil)  
    end
end

-- 判断table是否为空 返回:0为空 1为非空 -1为非table对象
function G_isTableNotEmpty(obj)
    if(type(obj)~="table")then
        return -1
    end

    if(next(obj)~=nil)then
        return 1
    else
        return 0
    end
end

-- 是否播放周年庆新版音乐
function G_isPlayYearNewMusic()
    if base.yearNewMusicSwitch==1 then
        local saveValue = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_playYearNewMusic")
        if tostring(saveValue)=="2" then
            return true
        end
    end
    return false
end

-- 通过buffid获取key
function G_getBuffKeyById(buffId)
    if buffId and buffEffectCfg[buffId] then
        return buffEffectCfg[buffId].key
    end
end

-- 获得军装是展示的一个展示效果
function G_displayArmyUniformEff(reward, parent, layerNum, clickHandler, effectEndFunc)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/armyUniform/armyUniformImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/armyUniform/armyUniformImage3.plist")

    local lotteryNum = SizeOfTable(reward)
    
    local effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    effectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    effectLayer:setAnchorPoint(ccp(0.5, 0))
    effectLayer:setPosition(G_VisibleSizeWidth / 2, 0)
    effectLayer:setOpacity(0)
    effectLayer:setTouchPriority(-(layerNum - 1) * 20 - 5)
    parent:addChild(effectLayer, 13)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(effectLayer:getContentSize().width / 2, G_VisibleSizeHeight - 460)
    effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        if effectEndFunc then
            effectEndFunc()
        end
    end
    local effectEnd = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate, effectEnd, fadeOut})
    effectSp:runAction(seq)
    
    local showRewardEndFlag = false
    local function clickRewardLayer()
        if showRewardEndFlag == true then
            if clickHandler then
                clickHandler()
            end
        end
    end
    local rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    rewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    rewardLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    rewardLayer:setOpacity(0)
    rewardLayer:setTouchPriority(-(layerNum - 1) * 20 - 5)
    parent:addChild(rewardLayer, 14)
    
    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(9, 9, 2, 2), function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5, 0.5))
    heiseSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    heiseSp:setOpacity(0)
    rewardLayer:addChild(heiseSp, 1)
    
    local oneRowNum = 3
    local cellWidth = (G_VisibleSizeWidth - 40) / oneRowNum
    local iconSpList = {}
    local lightSpList = {}
    local beginY = G_SH/2 + (150 * math.ceil(lotteryNum / oneRowNum))/2 - 75
    for k, v in pairs(reward) do
        local uniformVo = armyUniformVoApi:getUniformVo(v)
        local iconSp = armyUniformVoApi:getIconSp(uniformVo, {layerNum = layerNum + 1, showType = 0, bg = 1})
        iconSp:setAnchorPoint(ccp(0.5, 0.5))
        iconSp:setTouchPriority(-(layerNum - 1) * 20 - 6)
        rewardLayer:addChild(iconSp, 2)
        iconSp:setScale(0)
        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(rewardLayer))
        else
            iconSp:setPosition(k == 10 and G_VisibleSizeWidth / 2 or (20 + cellWidth / 2 + ((k - 1) % oneRowNum) * cellWidth), beginY - (math.floor((k - 1) / oneRowNum) * 150))
        end
        table.insert(iconSpList, iconSp)
        
        local uniformCfg = armyUniformVoApi:getUniformCfg(uniformVo.key)
        if uniformCfg and uniformCfg.quality then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. (uniformCfg.quality + 1) .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            rewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if (uniformCfg.quality + 1) == 5 then                
                local xuanzhuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan1.png")
                xuanzhuan1Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan1Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan1Sp:setVisible(false)
                rewardLayer:addChild(xuanzhuan1Sp, 1)
                table.insert(iconSp.childList, xuanzhuan1Sp)
                
                local xuanzhuan1Rotate = CCRotateBy:create(1, 90)
                local xuanzhuan1Repeat = CCRepeatForever:create(xuanzhuan1Rotate)
                xuanzhuan1Sp:runAction(xuanzhuan1Repeat)
                
                local xuanzhuan2Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan2.png")
                xuanzhuan2Sp:setAnchorPoint(ccp(0.5, 0.5))
                xuanzhuan2Sp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
                xuanzhuan2Sp:setVisible(false)
                rewardLayer:addChild(xuanzhuan2Sp, 1)
                table.insert(iconSp.childList, xuanzhuan2Sp)
                
                local xuanzhuan2Rotate = CCRotateBy:create(1, -90)
                local xuanzhuan2Repeat = CCRepeatForever:create(xuanzhuan2Rotate)
                xuanzhuan2Sp:runAction(xuanzhuan2Repeat)
            end
        end
    end
    
    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime, heiFadeIn})
    heiseSp:runAction(heiSeq)
    
    local function rwdHandler3()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2, scale3, scale4 = 1.2, 1, 2.4, 2
        for k, v in pairs(iconSpList) do
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1, scale1, scale1)
            local iconScale2 = CCScaleTo:create(time2, scale2, scale2)
            local acList = {iconDelayTime, iconScale1, iconScale2}
            if k == lotteryNum then
                local function iconShowHandler()
                    showRewardEndFlag = true
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList, iconShowFunc)
            end
            local iconSeq = G_getActionSequence(acList)
            v:runAction(iconSeq)
            delayTmp = delayTmp + 0.13
            
            if lightSpList and lightSpList[k] then
                local lightDelayTime = CCDelayTime:create(delayTmp)
                local function lightShowHandler()
                    if lightSpList and lightSpList[k] then
                        lightSpList[k]:setScale(scale3)
                        lightSpList[k]:setVisible(true)
                    end
                    if v.childList then
                        for kk, vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2, scale4, scale4)
                local lightFade2 = CCFadeTo:create(time2, 0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime, lightShowFunc, lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)

    local rwdSeq = G_getActionSequence({CCDelayTime:create(1), rwdFunc3})
    rewardLayer:runAction(rwdSeq)

    return rewardLayer, effectLayer
end



