-- 德国相关处理方法

--德国首充信息统计
function G_isFirstPay(payNum)
    if G_curPlatName()=="9005001" and G_Version>=12 then
        local vo=playerVoApi
        local buildVo=buildingVoApi:getBuildiingVoByBId(1)
        local regTime=(base.serverTime-vo:getRegdate())/60/60/24

        local tmpTb={}
        tmpTb["action"]="movgaSendFirstChargeData"
        tmpTb["parms"]={}
        tmpTb.parms.payNum=string.format("%.2f", payNum)
        tmpTb.parms.userLv=""..vo:getPlayerLevel()
        tmpTb.parms.buildLv=""..buildVo.level
        tmpTb.parms.chatLv=""..checkPointVoApi:getUnlockChapterNum()
        tmpTb.parms.isJoin=""..(vo:getPlayerAid()==0 and "false" or "true")
        tmpTb.parms.time=string.format("%.2f", regTime)
        tmpTb.parms.power=""..vo:getPlayerPower()
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    elseif (G_curPlatName()=="9005002" and G_Version>=12) or G_curPlatName()=="9005047" then
        local vo=playerVoApi
        local buildVo=buildingVoApi:getBuildiingVoByBId(1)
        local regTime=(base.serverTime-vo:getRegdate())/60/60/24

        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="103"
        tmpTb.parms.current=GetMoneyName()
        tmpTb.parms.payNum=string.format("%.2f", payNum)--tostring(math.ceil(payNum*100)/100)
        tmpTb.parms.userLv=tostring(vo:getPlayerLevel())
        tmpTb.parms.buildLv=tostring(buildVo.level)
        tmpTb.parms.chatLv=tostring(checkPointVoApi:getUnlockNum())
        tmpTb.parms.isJoin=tostring((vo:getPlayerAid()==0 and "false" or "true"))
        tmpTb.parms.time=string.format("%.2f", regTime)--tostring(math.ceil(regTime*100)/100)
        tmpTb.parms.power=tostring(vo:getPlayerPower())
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)

    end
end

--德国主建筑升级
function G_buildLv()
    -- print("德国主建筑升级......,,,,")
    if G_curPlatName()=="9005001" and G_Version>=13 then
        local tmpTb={}
        tmpTb["action"]="buildLv"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    elseif (G_curPlatName()=="9005002" and G_Version>=13) or G_curPlatName()=="9005047" then
        local vo=playerVoApi
        local buildVo=buildingVoApi:getBuildiingVoByBId(1)
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="105"
        tmpTb.parms.userLv=tostring(vo:getPlayerLevel())
        tmpTb.parms.buildLv=tostring(buildVo.level)
        tmpTb.parms.chapterLv=tostring(checkPointVoApi:getUnlockChapterNum())
        tmpTb.parms.hasTeam=tostring((vo:getPlayerAid()==0 and "false" or "true"))
        tmpTb.parms.fighting=tostring(vo:getPlayerPower())--玩家战斗力
        tmpTb.parms.isVip=tostring(playerVoApi:getBuygems()>0 and "true" or "false")--是否付费
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
end

--德国关卡升级
function G_chapterLv()
    -- print("德国关卡升级.......,,,,")
    if G_curPlatName()=="9005001" and G_Version>=13 then
        local tmpTb={}
        tmpTb["action"]="chapterLv"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    elseif (G_curPlatName()=="9005002" and G_Version>=13) or G_curPlatName()=="9005047" then
        local vo=playerVoApi
        local buildVo=buildingVoApi:getBuildiingVoByBId(1)
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="106"
        tmpTb.parms.userLv=tostring(vo:getPlayerLevel())
        tmpTb.parms.buildLv=tostring(buildVo.level)
        tmpTb.parms.chapterLv=tostring(checkPointVoApi:getUnlockChapterNum())
        tmpTb.parms.hasTeam=tostring((vo:getPlayerAid()==0 and "false" or "true"))
        tmpTb.parms.fighting=tostring(vo:getPlayerPower())--玩家战斗力
        tmpTb.parms.isVip=tostring(playerVoApi:getBuygems()==0 and "false" or "true")--是否付费
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
end

--德国绑定邮箱弹框
function G_bindEmail()
    if G_curPlatName()=="9005001" and G_Version>=12 then
        local tmpTb={}
        tmpTb["action"]="bindEmail"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    elseif (G_curPlatName()=="9005002" and G_Version>=12) or G_curPlatName()=="9005047" then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="102"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
end

--德国自由分享
function G_shareUrl_ger()
    if G_curPlatName()=="9005001" and G_Version>=21 then
        local title=getlocal("ger_share_url_title")
        local imageUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
        local tmpTb={}
        tmpTb["action"]="movgaShareUrl"
        tmpTb["parms"]={}
        tmpTb["parms"]["title"]=title
        tmpTb["parms"]["imageUrl"]=imageUrl
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ger_share_url_tip"),30)
    elseif G_curPlatName()=="9005002" and G_Version>=26 then
        local title=getlocal("ger_share_url_title")
        local imageUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="movgaShareUrl"
        tmpTb["parms"]["title"]=title
        tmpTb["parms"]["content"]=title
        tmpTb["parms"]["imageUrl"]=imageUrl
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end
end

--德国预登录接口，获取玩家平台id
function G_getMovgaId()
    if G_curPlatName()=="9005001" and G_Version>=12 then
        local tmpTb={}
        tmpTb["action"]="getMovgaId"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        return G_accessCPlusFunction(cjson)
    end
    return ""
end

--德国是否绑定邮箱
function G_movgaIsUserBindEmail()
    if G_curPlatName()=="9005001" and G_Version>=12 then
        local tmpTb={}
        tmpTb["action"]="movgaIsUserBindEmail"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        return G_accessCPlusFunction(cjson)=="1"
    elseif (G_curPlatName()=="9005002" and G_Version>=12) or G_curPlatName()=="9005047" then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="101"
        local cjson=G_Json.encode(tmpTb)
        return G_accessCPlusFunction(cjson)=="true"
    end
    return true
end

--德国完成新手引导
function G_movgaTrackCompletedTutorialEvent()
    if G_curPlatName()=="9005001" and G_Version>=12 then
        local tmpTb={}
        tmpTb["action"]="movgaTrackCompletedTutorialEvent"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    elseif (G_curPlatName()=="9005002" and G_Version>=12) or G_curPlatName()=="9005047" then
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="104"
        local cjson=G_Json.encode(tmpTb)
        return G_accessCPlusFunction(cjson)=="true"
    end
end

-- 德国单词中间加入空格
function G_gerAddSpaceStr()
    return G_getLS(""," ")
end