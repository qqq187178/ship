require "luascript/script/config/gameconfig/baseMoveCfg"

-- 基地搬家特效 api （装扮类）
baseMoveVoApi=
{   
    initTime = nil, -- 是否初始化
    
}

-- 清理数据
function baseMoveVoApi:clear()
    self.initTime = nil
    self.moveData = nil
    self.usedMoveId = nil
end

-- 本服数据同步
function baseMoveVoApi:initData(data)

    if data then

        self.initTime = base.serverTime

        if data.moves then
            self.moveData = data.moves
        end

        if data.move then
            self.usedMoveId = data.move
        end
    end
end

-- 请求初始化数据
function baseMoveVoApi:requestGetData(callBack, flag)
    if callBack then
        callBack()
    end
end

-- 请求 使用皮肤
function baseMoveVoApi:requestUseMove(callBack,skinId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:baseMove_set(requestCallBack,skinId)
end

function baseMoveVoApi:getCfg(key)
    if key then
        return baseMoveCfg[key]
    else
        return baseMoveCfg
    end
end

function baseMoveVoApi:checkOpen()
    return G_checkSwitchOpen("baseMoveSwitch")
end

function baseMoveVoApi:getUseMoveId()
    if self.usedMoveId and self.usedMoveId > 0 then
        local statusCd = self:getMoveDataById(self.usedMoveId)
        if statusCd == 0 or (statusCd > 0 and base.serverTime <= statusCd) then
            return self.usedMoveId,statusCd
        end
    end
    return 0,0
end

function baseMoveVoApi:getMoveCfgById(id)
    return self:getCfg("main")[id]
end

function baseMoveVoApi:getMoveDataById(id)
    if id == 0 then
        return 0
    end
    local cfg = self:getMoveCfgById(id)
    if cfg and cfg.free == 1 then
        return 0
    end
    if self.moveData and self.moveData[tostring(id)] then
        return self.moveData[tostring(id)]
    end
end

function baseMoveVoApi:getTotalBuffDescStr()
    local descTb = {}
    local attUpForAll,spAttUpAll = self:getTotalAtt()
    if attUpForAll then
        for k,v in pairs(attUpForAll) do
            local strTb = G_getBuffDesc(k,v)
            if strTb and SizeOfTable(strTb) > 0 then
                table.insert(descTb,{strTb[1].."+"..strTb[2]})
            end
        end
    end
    -- if spAttUpAll then
    --     for k,v in pairs(spAttUpAll) do
    --         local strTb = G_getBuffDesc(k,v,true)
    --         if strTb and SizeOfTable(strTb) > 0 then
    --             table.insert(descTb,{strTb[1].."+"..strTb[2]})
    --         end
    --     end
    -- end
    return descTb
end

function baseMoveVoApi:getShowSkinIndexTb()
    local skinTb = {}--0代表默认皮肤
    local skinCfgList = self:getCfg("main")
    if skinCfgList then
        for k, v in pairs(skinCfgList) do
            if v.areaShow == 0 or (G_isZhCNorZhTW() == false and v.areaShow == 2) or (G_isZhCNorZhTW() == true and v.areaShow == 1) then
                if v.id and v.isShow == 1 then
                    table.insert(skinTb,v.id)
                end
            end
        end
    end
    return skinTb
end

function baseMoveVoApi:getMoveDayCfg(skinId,dayIndex)
    if skinId and dayIndex and skinId > 0 and dayIndex > 0 then
        local skinCfg = self:getMoveCfgById(skinId)
        if skinCfg and skinCfg.days and dayIndex <= SizeOfTable(skinCfg.days) then
            return skinCfg.days[dayIndex]
        end
    end
    return nil
end

--获得某皮肤的使用属性
-- 使用属性包含shipType1、attUp1两个字段，当当前皮肤生效（永久型的被选中，或限时皮肤生效且useAttExist=1），则相应shipType1的船类型（如果没有shipType1字段则表示对所有舰船生效）战斗时将增加attUp1相应的属性。
function baseMoveVoApi:getUseAtt(skinId,day)
    if skinId and day then
        local skinCfg = self:getMoveCfgById(skinId)
        if skinCfg then
            if day == 0 or (day > 0 and skinCfg.useAttExist and skinCfg.useAttExist == 1) then
                return skinCfg.attUp1, skinCfg.shipType1, skinCfg.spAttUp1
            end
        end
    end
    return nil
end

--获得某皮肤的拥有属性
-- 拥有属性包含shipType2、attUp2、spAttUp三个字段，
-- 当玩家获得永久皮肤时即生效，
-- 对于shipType2的船类型（如果没有shipType2字段则表示对所有舰船生效）直接加上相应的attUp2相应的属性（注意与使用属性的区别，这个是类似养成线一样累加加上。）另外如果有spAttUp则相应增加数值。
function baseMoveVoApi:getOwnAtt(skinId,day)
    if skinId and day and day == 0 then
        local skinCfg = self:getMoveCfgById(skinId)
        if skinCfg then
            return skinCfg.attUp2, skinCfg.shipType2, skinCfg.spAttUp2
        end
    end
    return nil
end

function baseMoveVoApi:getPropList(skinId)
    local temp = {}
    local temp1 = {}        --去重
    local statusCd = self:getMoveDataById(skinId)
    local skinCfg = self:getMoveCfgById(skinId)
    if skinCfg then
        local useDays = skinCfg.days
        local useProps = skinCfg.itemId
        for key, value in pairs(useDays) do
            local p = {}
            p[useProps[key]] = 1
            local state = -1  --未拥有
            local propNum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(useProps[key]))) or 0
            if propNum > 0 then
                state = 1     --已经拥有
            end
            if not temp1[value] then
                temp1[value] = value
                temp[#temp + 1] = {pro = {p = p},day = value,state = state,propId = useProps[key]}
            end
        end
    end
    table.sort(temp,function(t1,t2)
        return t1.day < t2.day
    end)
    return temp
end

--使用道具获得新皮肤
function baseMoveVoApi:changeMoveByUseProp(skinId,propId,callback,layerNum)
    if skinId and propId then
        local propNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(propId))) or 0
        if propNum <= 0 then--道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),30)
            do return end
        end
        -- 使用皮肤类道具
        if propCfg[propId].useGetBaseMove == nil then
            do return end
        end

        -- 准备使用的装扮id
        local useSkinId = propCfg[propId].useGetBaseMove.id
        local nowSkinId = self:getUseMoveId()

        local function usePropsCallback()
            local function callbackUseProc(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    --统计使用物品
                    statisticsHelper:useItem(propId,1)
                    local str = getlocal("use_prop_success",{getlocal(propCfg[propId].name)})
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
                    if sData and sData.data then
                        if sData.data.reward then
                            local reward=FormatItem(sData.data.reward,false)
                            G_showRewardTip(reward)
                        end
                    end
                    if callback then
                        callback()
                    end
                end
            end
            socketHelper:useProc(tonumber(RemoveFirstChar(propId)),nil,callbackUseProc)
        end
        if useSkinId~=nowSkinId and nowSkinId ~= 0 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),usePropsCallback,getlocal("dialog_title_prompt"),getlocal("baseMove_useSkin_prompt",{getlocal(propCfg[propId].name)}),nil,layerNum+1)
        else
            usePropsCallback()
        end
    end
end

-- 获取拥有增加的总属性（拥有属性全是对自身加的，是老格式）
function baseMoveVoApi:getTotalAtt()
    local attUpForAll = {}
    local spAttUpAll = {}
    if self.moveData then
        for k,v in pairs(self.moveData) do
            if v and v == 0 then
                local skinCfg = self:getMoveCfgById(tonumber(k))
                if skinCfg then
                    if skinCfg.attUp2 then
                        for k2,v2 in pairs(skinCfg.attUp2) do
                            if attUpForAll[k2] == nil then
                                attUpForAll[k2] = v2
                            else
                                attUpForAll[k2] = attUpForAll[k2] + v2
                            end
                        end
                    end
                end
            end
        end
    end
    return attUpForAll,spAttUpAll
end

-- 小船小车皮肤展示（仅UI层使用）
function baseMoveVoApi:getMoveSpByCfgId(skinId,sp)

    skinId = tonumber(skinId)
    local cfg = self:getMoveCfgById(skinId)
    local plistTb = {}
    local plistName = "public/baseMove/baseMoveImage_"..skinId
    G_ap(plistName)
    table.insert(plistTb, plistName)

    -- tag必须有，从17001开始，到17006，如果超过17006，需要baseMoveSkinTab中修改循环长度
    if skinId == 1 then
        self:addSkinEffectAction_1(sp)
    elseif skinId == 2 then
        self:addSkinEffectAction_2(sp)
    elseif skinId == 3 then
        self:addSkinEffectAction_3(sp)
    elseif skinId == 4 then
        self:addSkinEffectAction_4(sp)
    elseif skinId == 5 then
        self:addSkinEffectAction_5(sp)
    elseif skinId == 6 then
        self:addSkinEffectAction_6(sp)
    elseif skinId == 7 then
        self:addSkinEffectAction_7(sp)
    end

    return sp, plistTb
end

-- 获取映射的属性配置
function baseMoveVoApi:getMapAttCfg(mapKey)
    local cfg = self:getCfg("attUp")[mapKey]
    return cfg
end

-- 获取敌方buff描述(减少敌方属性)
function baseMoveVoApi:getEnemyBuffDesc(buffMapKey, buffValue)
    local str = {}
    local buffCfg = self:getMapAttCfg(buffMapKey)
    local buffKey = buffCfg.attr
    local buffShipType = buffCfg.shipType
    str[1] = getlocal("baseMove_buffEnemy",{getlocal("alienArms_ship_name"..buffShipType), getlocal("superEquip_attUp_"..buffKey)})
    str[2] = buffValue * 100 .. "%"
    return str
end

--获取围墙列表
function baseMoveVoApi:getShowWallIndexTb()
    local moveTb = {0} --0是默认
    local cfg = self:getCfg("main")
    if cfg then
        for i=1,SizeOfTable(cfg) do
            if G_isZhCNorZhTW() == false and (cfg[i].areaShow == 0 or cfg[i].areaShow == 2) then
                table.insert(moveTb,2,i)
            elseif  G_isZhCNorZhTW() == true and (cfg[i].areaShow == 0 or cfg[i].areaShow == 1) then
                table.insert(moveTb,2,i)
            end
        end
    end
    return moveTb
end

function baseMoveVoApi:getMovePicByCfgId(skinId)
    skinId = tonumber(skinId)
    local cfg = self:getCfg("main")
    if cfg[skinId] then
        return cfg[skinId].pic,cfg[skinId].id
    end
    return nil
end

-- 轨道1特效 （UI特效展示使用）
function baseMoveVoApi:addSkinEffectAction_1(sp)

    sp:setVisible(false)
    local diffTime = 1.5

    local downSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_1_down1_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.25), childNum=4, tag=17001, opacity=0, scale=1.6})
    local downSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_1_down1_2.png", {noTouch=true, anchorCcp=ccp(0.5,0.25), childNum=1, tag=17002, scale=1.6})

    local spDelayAc1 = CCDelayTime:create(0.5)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(1.5)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, CCDelayTime:create(diffTime)})
    sp:runAction(CCRepeatForever:create(seq))

    local down1Fade1 = CCFadeIn:create(0.01)
    local down1Ac = G_getImageSequenceAnimate("baseMove_1_down1_", 1, 15, 0.1)
    local down1Fade2 = CCFadeOut:create(0.01)
    local down1DelayAc = CCDelayTime:create(0.48)
    local down1Seq = G_getActionSequence({down1Fade1, down1Ac, down1Fade2, down1DelayAc, CCDelayTime:create(diffTime)})
    downSp1:runAction(CCRepeatForever:create(down1Seq))
    
    local down2Fade1 = CCFadeIn:create(0.01)
    local down2Ac = G_getImageSequenceAnimate("baseMove_1_down2_", 1, 15, 0.1)
    local down2Fade2 = CCFadeOut:create(0.01)
    local down2DelayAc = CCDelayTime:create(0.48)
    local down1Seq = G_getActionSequence({down2Fade1, down2Ac, down2Fade2, down2DelayAc, CCDelayTime:create(diffTime)})
    downSp2:runAction(CCRepeatForever:create(down1Seq))
end

-- 轨道2特效 （UI特效展示使用）
function baseMoveVoApi:addSkinEffectAction_2(sp)

    -- local diffTime = 0.5

    local downSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_2_down1_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=5, tag=17001, opacity=0, scale=1.6})
    G_setBlendFunc(downSp1, GL_SRC_ALPHA, GL_ONE)
    local downSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_2_down2_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=1, tag=17002, opacity=0, scale=1.6})

    local upSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_2_up1_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=5, tag=17003, opacity=0, scale=1.6})
    G_setBlendFunc(upSp1, GL_SRC_ALPHA, GL_ONE)
    local upSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_2_up2_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=1, tag=17004, opacity=0, scale=1.6})
    G_setBlendFunc(upSp2, GL_SRC_ALPHA, GL_ONE)

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(1.9+2.1)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local spDelayAc3 = CCDelayTime:create(1.9)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, spDelayAc3})
    sp:runAction(CCRepeatForever:create(seq))

    local up1Fade1 = CCFadeIn:create(0.001)
    local up1Ac = G_getImageSequenceAnimate("baseMove_2_up1_", 1, 40, 0.1)
    local up1Fade2 = CCFadeOut:create(0.001)
    local up1DelayAc1 = CCDelayTime:create(4)
    local up1Seq = G_getActionSequence({up1Fade1, up1Ac, up1Fade2, up1DelayAc1})
    upSp1:runAction(CCRepeatForever:create(up1Seq))

    local up2Fade1 = CCFadeIn:create(0.001)
    local up2Ac = G_getImageSequenceAnimate("baseMove_2_up2_", 1, 40, 0.1)
    local up2Fade2 = CCFadeOut:create(0.001)
    local up2DelayAc1 = CCDelayTime:create(4)
    local up2Seq = G_getActionSequence({up2Fade1, up2Ac, up2Fade2, up2DelayAc1})
    upSp2:runAction(CCRepeatForever:create(up2Seq))

    local down1DelayAc1 = CCDelayTime:create(4)
    local down1Fade1 = CCFadeIn:create(0.001)
    local down1Ac = G_getImageSequenceAnimate("baseMove_2_down1_", 1, 30, 0.1)
    local down1Fade2 = CCFadeOut:create(0.001)
    local down1DelayAc2 = CCDelayTime:create(1)
    local down1Seq = G_getActionSequence({down1DelayAc1,down1Fade1, down1Ac, down1Fade2, down1DelayAc2})
    downSp1:runAction(CCRepeatForever:create(down1Seq))

    local down2DelayAc1 = CCDelayTime:create(4)
    local down2Fade1 = CCFadeIn:create(0.001)
    local down2Ac = G_getImageSequenceAnimate("baseMove_2_down2_", 1, 30, 0.1)
    local down2Fade2 = CCFadeOut:create(0.001)
    local down2DelayAc2 = CCDelayTime:create(1)
    local down2Seq = G_getActionSequence({down2DelayAc1, down2Fade1, down2Ac, down2Fade2, down2DelayAc2})
    downSp2:runAction(CCRepeatForever:create(down2Seq))
end

-- 轨道3特效 （UI特效展示使用）
function baseMoveVoApi:addSkinEffectAction_3(sp)

    -- local diffTime = 0.5

    local downSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_3_downa1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=5, tag=17001, opacity=0, scale=1.6})
    G_setBlendFunc(downSp1, GL_SRC_ALPHA, GL_ONE)
    local downSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_3_downb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=1, tag=17002, opacity=0, scale=1.6})

    local upSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_3_upa1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=5, tag=17003, opacity=0, scale=1.6})
    G_setBlendFunc(upSp1, GL_SRC_ALPHA, GL_ONE)
    local upSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_3_upb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=1, tag=17004, opacity=0, scale=1.6})
    G_setBlendFunc(upSp2, GL_SRC_ALPHA, GL_ONE)

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(0.9+2)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local spDelayAc3 = CCDelayTime:create(2)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, spDelayAc3})
    sp:runAction(CCRepeatForever:create(seq))

    local up1Fade1 = CCFadeIn:create(0.001)
    local up1Ac = G_getImageSequenceAnimate("baseMove_3_upa", 1, 30, 0.1)
    local up1Fade2 = CCFadeOut:create(0.001)
    local up1DelayAc1 = CCDelayTime:create(4)
    local up1Seq = G_getActionSequence({up1Fade1, up1Ac, up1Fade2, up1DelayAc1})
    upSp1:runAction(CCRepeatForever:create(up1Seq))

    local up2Fade1 = CCFadeIn:create(0.001)
    local up2Ac = G_getImageSequenceAnimate("baseMove_3_upb", 1, 30, 0.1)
    local up2Fade2 = CCFadeOut:create(0.001)
    local up2DelayAc1 = CCDelayTime:create(4)
    local up2Seq = G_getActionSequence({up2Fade1, up2Ac, up2Fade2, up2DelayAc1})
    upSp2:runAction(CCRepeatForever:create(up2Seq))

    local down1DelayAc1 = CCDelayTime:create(3)
    local down1Fade1 = CCFadeIn:create(0.001)
    local down1Ac = G_getImageSequenceAnimate("baseMove_3_downa", 1, 30, 0.1)
    local down1Fade2 = CCFadeOut:create(0.001)
    local down1DelayAc2 = CCDelayTime:create(1)
    local down1Seq = G_getActionSequence({down1DelayAc1,down1Fade1, down1Ac, down1Fade2, down1DelayAc2})
    downSp1:runAction(CCRepeatForever:create(down1Seq))

    local down2DelayAc1 = CCDelayTime:create(3)
    local down2Fade1 = CCFadeIn:create(0.001)
    local down2Ac = G_getImageSequenceAnimate("baseMove_3_downb", 1, 30, 0.1)
    local down2Fade2 = CCFadeOut:create(0.001)
    local down2DelayAc2 = CCDelayTime:create(1)
    local down2Seq = G_getActionSequence({down2DelayAc1, down2Fade1, down2Ac, down2Fade2, down2DelayAc2})
    downSp2:runAction(CCRepeatForever:create(down2Seq))
end

-- 轨道4特效 （UI特效展示使用）
function baseMoveVoApi:addSkinEffectAction_4(sp)

    -- local diffTime = 0.5

    local downSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_4_downa1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=5, tag=17001, opacity=0, scale=1.6})
    G_setBlendFunc(downSp1, GL_SRC_ALPHA, GL_ONE)
    local downSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_4_downb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=1, tag=17002, opacity=0, scale=1.6})

    local upSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_4_upa1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=5, tag=17003, opacity=0, scale=1.6})
    G_setBlendFunc(upSp1, GL_SRC_ALPHA, GL_ONE)
    local upSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_4_upb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=1, tag=17004, opacity=0, scale=1.6})
    G_setBlendFunc(upSp2, GL_SRC_ALPHA, GL_ONE)

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(2.3)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local spDelayAc3 = CCDelayTime:create(2)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, spDelayAc3})
    sp:runAction(CCRepeatForever:create(seq))

    local up1Fade1 = CCFadeIn:create(0.001)
    local up1Ac = G_getImageSequenceAnimate("baseMove_4_upa", 1, 30, 0.1)
    local up1Fade2 = CCFadeOut:create(0.001)
    local up1DelayAc1 = CCDelayTime:create(4)
    local up1Seq = G_getActionSequence({up1Fade1, up1Ac, up1Fade2, up1DelayAc1})
    upSp1:runAction(CCRepeatForever:create(up1Seq))

    local up2Fade1 = CCFadeIn:create(0.001)
    local up2Ac = G_getImageSequenceAnimate("baseMove_4_downa", 1, 30, 0.1)
    local up2Fade2 = CCFadeOut:create(0.001)
    local up2DelayAc1 = CCDelayTime:create(4)
    local up2Seq = G_getActionSequence({up2Fade1, up2Ac, up2Fade2, up2DelayAc1})
    upSp2:runAction(CCRepeatForever:create(up2Seq))

    local down1DelayAc1 = CCDelayTime:create(3)
    local down1Fade1 = CCFadeIn:create(0.001)
    local down1Ac = G_getImageSequenceAnimate("baseMove_4_upb", 1, 30, 0.1)
    local down1Fade2 = CCFadeOut:create(0.001)
    local down1DelayAc2 = CCDelayTime:create(1)
    local down1Seq = G_getActionSequence({down1DelayAc1,down1Fade1, down1Ac, down1Fade2, down1DelayAc2})
    downSp1:runAction(CCRepeatForever:create(down1Seq))

    local down2DelayAc1 = CCDelayTime:create(3)
    local down2Fade1 = CCFadeIn:create(0.001)
    local down2Ac = G_getImageSequenceAnimate("baseMove_4_downb", 1, 30, 0.1)
    local down2Fade2 = CCFadeOut:create(0.001)
    local down2DelayAc2 = CCDelayTime:create(1)
    local down2Seq = G_getActionSequence({down2DelayAc1, down2Fade1, down2Ac, down2Fade2, down2DelayAc2})
    downSp2:runAction(CCRepeatForever:create(down2Seq))
end

-- 轨道5特效 （UI特效展示使用）
function baseMoveVoApi:addSkinEffectAction_5(sp)

    local posX,posY = G_getPx(sp),G_getPy(sp)

    local outUpSp = G_addSp(sp:getParent(), ccp(posX,posY), "baseMove_5_upa1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=5, tag=17001, opacity=0, scale=1.6})
    G_setBlendFunc(outUpSp, GL_SRC_ALPHA, GL_ONE)
    local outDownSp = G_addSp(sp:getParent(), ccp(posX,posY), "baseMove_5_downa1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=1, tag=17002, opacity=0, scale=1.6})
    G_setBlendFunc(outDownSp, GL_SRC_ALPHA, GL_ONE)

    local inUpSp1 = G_addSp(sp:getParent(), ccp(posX,posY), "baseMove_5_upb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=5, tag=17003, opacity=0, scale=1.6})
    local inUpSp2 = G_addSp(sp:getParent(), ccp(posX,posY), "baseMove_5_upc1.png", {noTouch=true, anchorCcp=ccp(0.5,0.15), childNum=5, tag=17004, opacity=0, scale=1.6})
    G_setBlendFunc(inUpSp2, GL_SRC_ALPHA, GL_ONE)
    local inDownSp = G_addSp(sp:getParent(), ccp(posX,posY), "baseMove_5_downb1.png", {noTouch=true, anchorCcp=ccp(0.5,0.12), childNum=1, tag=17005, opacity=0, scale=1.6})
    G_setBlendFunc(inDownSp, GL_SRC_ALPHA, GL_ONE)

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(2.9)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            sp:setOpacity(0)
            sp:setPosition(ccp(posX,posY + 50))
            sp:setVisible(true)

            local fadeTo = CCFadeTo:create(0.1,255)
            local moveTo = CCMoveTo:create(0.1,ccp(posX,posY))
            sp:runAction(CCSpawn:createWithTwoActions(fadeTo,moveTo))
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local spDelayAc3 = CCDelayTime:create(1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, spDelayAc3})
    sp:runAction(CCRepeatForever:create(seq))

    local outUpFade1 = CCFadeIn:create(0.001)
    local outUpAc = G_getImageSequenceAnimate("baseMove_5_upa", 1, 30, 0.1)
    local outUpFade2 = CCFadeOut:create(0.001)
    local outUpDelayAc = CCDelayTime:create(3)
    local outUpSeq = G_getActionSequence({outUpFade1, outUpAc, outUpFade2, outUpDelayAc})
    outUpSp:runAction(CCRepeatForever:create(outUpSeq))

    local outDownFade1 = CCFadeIn:create(0.001)
    local outDownAc = G_getImageSequenceAnimate("baseMove_5_downa", 1, 30, 0.1)
    local outDownFade2 = CCFadeOut:create(0.001)
    local outDownDelayAc = CCDelayTime:create(3)
    local outDownSeq = G_getActionSequence({outDownFade1, outDownAc, outDownFade2, outDownDelayAc})
    outDownSp:runAction(CCRepeatForever:create(outDownSeq))

    local inUpDelayAc1 = CCDelayTime:create(3)
    local inUpFade1 = CCFadeIn:create(0.001)
    local inUpAc1 = G_getImageSequenceAnimate("baseMove_5_upb", 1, 30, 0.1)
    local inUpFade2 = CCFadeOut:create(0.001)
    local inUpSeq1 = G_getActionSequence({inUpDelayAc1, inUpFade1, inUpAc1, inUpFade2})
    inUpSp1:runAction(CCRepeatForever:create(inUpSeq1))

    local inUpDelayAc2 = CCDelayTime:create(3)
    local inUpFade3 = CCFadeIn:create(0.001)
    local inUpAc2 = G_getImageSequenceAnimate("baseMove_5_upc", 1, 30, 0.1)
    local inUpFade4 = CCFadeOut:create(0.001)
    local inUpSeq2 = G_getActionSequence({inUpDelayAc2, inUpFade3, inUpAc2, inUpFade4})
    inUpSp2:runAction(CCRepeatForever:create(inUpSeq2))

    local inDownDelayAc = CCDelayTime:create(3)
    local inDownFade1 = CCFadeIn:create(0.001)
    local inDownAc = G_getImageSequenceAnimate("baseMove_5_downb", 1, 30, 0.1)
    local inDownFade2 = CCFadeOut:create(0.001)
    local inDownSeq = G_getActionSequence({inDownDelayAc, inDownFade1, inDownAc, inDownFade2})
    inDownSp:runAction(CCRepeatForever:create(inDownSeq))
end

-- 轨道6特效 （UI特效展示使用）
function baseMoveVoApi:addSkinEffectAction_6(sp)

    local spScale = 1.6

    local downSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_6_down1_1.png", {noTouch=true, anchorCcp=ccp(0.485,0.11), childNum=5, tag=17001, opacity=0, scale=spScale})
    G_setBlendFunc(downSp1, GL_SRC_ALPHA, GL_ONE)
    local downSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_6_down2_1.png", {noTouch=true, anchorCcp=ccp(0.485,0.11), childNum=1, tag=17002, opacity=0, scale=spScale})
    local downSp3 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_6_down3_1.png", {noTouch=true, anchorCcp=ccp(0.485,0.11), childNum=1, tag=17003, opacity=0, scale=spScale})

    local upSp1 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_6_up1_1.png", {noTouch=true, anchorCcp=ccp(0.52,0.11), childNum=5, tag=17004, opacity=0, scale=spScale})
    G_setBlendFunc(upSp1, GL_SRC_ALPHA, GL_ONE)
    local upSp2 = G_addSp(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), "baseMove_6_up2_1.png", {noTouch=true, anchorCcp=ccp(0.52,0.11), childNum=1, tag=17005, opacity=0, scale=spScale})

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(0.9+2)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local spDelayAc3 = CCDelayTime:create(2)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, spDelayAc3})
    sp:runAction(CCRepeatForever:create(seq))

    local up1Fade1 = CCFadeIn:create(0.001)
    local up1Ac = G_getImageSequenceAnimate("baseMove_6_up1_", 1, 30, 0.1)
    local up1Fade2 = CCFadeOut:create(0.001)
    local up1DelayAc1 = CCDelayTime:create(4)
    local up1Seq = G_getActionSequence({up1Fade1, up1Ac, up1Fade2, up1DelayAc1})
    upSp1:runAction(CCRepeatForever:create(up1Seq))

    local up2Fade1 = CCFadeIn:create(0.001)
    local up2Ac = G_getImageSequenceAnimate("baseMove_6_up2_", 1, 30, 0.1)
    local up2Fade2 = CCFadeOut:create(0.001)
    local up2DelayAc1 = CCDelayTime:create(4)
    local up2Seq = G_getActionSequence({up2Fade1, up2Ac, up2Fade2, up2DelayAc1})
    upSp2:runAction(CCRepeatForever:create(up2Seq))

    local down1DelayAc1 = CCDelayTime:create(3)
    local down1Fade1 = CCFadeIn:create(0.001)
    local down1Ac = G_getImageSequenceAnimate("baseMove_6_down1_", 1, 30, 0.1)
    local down1Fade2 = CCFadeOut:create(0.001)
    local down1DelayAc2 = CCDelayTime:create(1)
    local down1Seq = G_getActionSequence({down1DelayAc1,down1Fade1, down1Ac, down1Fade2, down1DelayAc2})
    downSp1:runAction(CCRepeatForever:create(down1Seq))

    local down2DelayAc1 = CCDelayTime:create(3)
    local down2Fade1 = CCFadeIn:create(0.001)
    local down2Ac = G_getImageSequenceAnimate("baseMove_6_down2_", 1, 30, 0.1)
    local down2Fade2 = CCFadeOut:create(0.001)
    local down2DelayAc2 = CCDelayTime:create(1)
    local down2Seq = G_getActionSequence({down2DelayAc1, down2Fade1, down2Ac, down2Fade2, down2DelayAc2})
    downSp2:runAction(CCRepeatForever:create(down2Seq))

    local down3DelayAc1 = CCDelayTime:create(3)
    local down3Fade1 = CCFadeIn:create(0.001)
    local down3Ac = G_getImageSequenceAnimate("baseMove_6_down3_", 1, 30, 0.1)
    local down3Fade2 = CCFadeOut:create(0.001)
    local down3DelayAc2 = CCDelayTime:create(1)
    local down3Seq = G_getActionSequence({down3DelayAc1, down3Fade1, down3Ac, down3Fade2, down3DelayAc2})
    downSp3:runAction(CCRepeatForever:create(down3Seq))
end

-- 轨道7特效 （UI特效展示使用）
local baseMoveEffect7PreviewOffsetY = -35

function baseMoveVoApi:addSkinEffectAction_7(sp)

    local posX,posY = G_getPx(sp),G_getPy(sp)
    -- 轨道7资源的视觉基准比基地原点高约35像素，特效层单独下移，基地节点保持原位
    local effectPosY = posY + baseMoveEffect7PreviewOffsetY
    local spScale = 1.6
    local anchorCcp = ccp(0.5,0.12)

    local downSp1 = G_addSp(sp:getParent(), ccp(posX,effectPosY), "baseMove_7_down1_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=5, tag=17001, opacity=0, scale=spScale})
    G_setBlendFunc(downSp1, GL_SRC_ALPHA, GL_ONE)
    local downCbSp = G_addSp(sp:getParent(), ccp(posX,effectPosY), "baseMove_7_downcb_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=4, tag=17002, opacity=0, scale=spScale})
    local downSp2 = G_addSp(sp:getParent(), ccp(posX,effectPosY), "baseMove_7_down2_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=1, tag=17003, opacity=0, scale=spScale})
    G_setBlendFunc(downSp2, GL_SRC_ALPHA, GL_ONE)

    local upSp1 = G_addSp(sp:getParent(), ccp(posX,effectPosY), "baseMove_7_up1_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=5, tag=17004, opacity=0, scale=spScale})
    G_setBlendFunc(upSp1, GL_SRC_ALPHA, GL_ONE)
    local upCbSp = G_addSp(sp:getParent(), ccp(posX,effectPosY), "baseMove_7_upcb_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=4, tag=17005, opacity=0, scale=spScale})
    local upSp2 = G_addSp(sp:getParent(), ccp(posX,effectPosY), "baseMove_7_up2_1.png", {noTouch=true, anchorCcp=anchorCcp, childNum=1, tag=17006, opacity=0, scale=spScale})
    G_setBlendFunc(upSp2, GL_SRC_ALPHA, GL_ONE)

    local spDelayAc1 = CCDelayTime:create(1.3)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local spDelayAc2 = CCDelayTime:create(3.7)
    local function setOpacityHandler2()
        if G_isNull(sp) == false then
            -- 与轨道5保持一致：基地从轨道上方快速下落并淡入
            sp:setOpacity(0)
            sp:setPosition(ccp(posX,posY + 50))
            sp:setVisible(true)

            local fadeTo = CCFadeTo:create(0.1,255)
            local moveTo = CCMoveTo:create(0.1,ccp(posX,posY))
            sp:runAction(CCSpawn:createWithTwoActions(fadeTo,moveTo))
        end
    end
    local setOpacityFunc2 = CCCallFunc:create(setOpacityHandler2)
    local spDelayAc3 = CCDelayTime:create(2)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1, spDelayAc2, setOpacityFunc2, spDelayAc3})
    sp:runAction(CCRepeatForever:create(seq))

    local up1Fade1 = CCFadeIn:create(0.001)
    local up1Ac = G_getImageSequenceAnimate("baseMove_7_up1_", 1, 30, 0.1)
    local up1Fade2 = CCFadeOut:create(0.001)
    local up1DelayAc = CCDelayTime:create(4)
    local up1Seq = G_getActionSequence({up1Fade1, up1Ac, up1Fade2, up1DelayAc})
    upSp1:runAction(CCRepeatForever:create(up1Seq))

    local upCbFade1 = CCFadeIn:create(0.001)
    local upCbAc = G_getImageSequenceAnimate("baseMove_7_upcb_", 1, 30, 0.1)
    local upCbFade2 = CCFadeOut:create(0.001)
    local upCbDelayAc = CCDelayTime:create(4)
    local upCbSeq = G_getActionSequence({upCbFade1, upCbAc, upCbFade2, upCbDelayAc})
    upCbSp:runAction(CCRepeatForever:create(upCbSeq))

    local up2Ac = CCRepeat:create(G_getImageSequenceAnimate("baseMove_7_up2_", 1, 10, 0.1), 3)
    local up2OpacityAc = G_getActionSequence({CCFadeIn:create(0.3), CCDelayTime:create(1.7), CCFadeOut:create(0.5)})
    local up2Spawn = CCSpawn:createWithTwoActions(up2Ac,up2OpacityAc)
    local up2Seq = G_getActionSequence({up2Spawn, CCDelayTime:create(4)})
    upSp2:runAction(CCRepeatForever:create(up2Seq))

    local down1DelayAc = CCDelayTime:create(3)
    local down1Fade1 = CCFadeIn:create(0.001)
    local down1Ac = G_getImageSequenceAnimate("baseMove_7_down1_", 1, 30, 0.1)
    local down1Fade2 = CCFadeOut:create(0.001)
    local down1DelayAc2 = CCDelayTime:create(1)
    local down1Seq = G_getActionSequence({down1DelayAc, down1Fade1, down1Ac, down1Fade2, down1DelayAc2})
    downSp1:runAction(CCRepeatForever:create(down1Seq))

    local downCbDelayAc = CCDelayTime:create(3)
    local downCbFade1 = CCFadeIn:create(0.001)
    local downCbAc = G_getImageSequenceAnimate("baseMove_7_downcb_", 1, 30, 0.1)
    local downCbFade2 = CCFadeOut:create(0.001)
    local downCbDelayAc2 = CCDelayTime:create(1)
    local downCbSeq = G_getActionSequence({downCbDelayAc, downCbFade1, downCbAc, downCbFade2, downCbDelayAc2})
    downCbSp:runAction(CCRepeatForever:create(downCbSeq))

    local down2DelayAc = CCDelayTime:create(3)
    local down2Ac = CCRepeat:create(G_getImageSequenceAnimate("baseMove_7_down2_", 1, 10, 0.1), 3)
    local down2OpacityAc = G_getActionSequence({CCFadeIn:create(0.3), CCDelayTime:create(1.7), CCFadeOut:create(0.5)})
    local down2Spawn = CCSpawn:createWithTwoActions(down2Ac,down2OpacityAc)
    local down2Seq = G_getActionSequence({down2DelayAc, down2Spawn, CCDelayTime:create(1)})
    downSp2:runAction(CCRepeatForever:create(down2Seq))
end

-- 播放基地移动特效（世界地图）
-- direct: 1=起飞 2=降落
function baseMoveVoApi:playBaseMoveEffect(baseSp,moveId,direct,cb)
    if moveId == 1 then
        if direct == 1 then
            baseMoveVoApi:playMoveEffect_1_1(baseSp, cb)
        else
            baseMoveVoApi:playMoveEffect_1_2(baseSp, cb)
        end
    elseif moveId == 2 then
        if direct == 1 then
            baseMoveVoApi:playMoveEffect_2_1(baseSp, cb)
        else
            baseMoveVoApi:playMoveEffect_2_2(baseSp, cb)
        end
    elseif moveId == 3 then
        if direct == 1 then
            baseMoveVoApi:playMoveEffect_3_1(baseSp, cb)
        else
            baseMoveVoApi:playMoveEffect_3_2(baseSp, cb)
        end
    elseif moveId == 4 then
        if direct == 1 then
            baseMoveVoApi:playMoveEffect_4_1(baseSp, cb)
        else
            baseMoveVoApi:playMoveEffect_4_2(baseSp, cb)
        end
    elseif moveId == 5 then
        if direct == 1 then
            baseMoveVoApi:playMoveEffect_5_1(baseSp, cb)
        else
            baseMoveVoApi:playMoveEffect_5_2(baseSp, cb)
        end
    elseif moveId == 6 then
        if direct == 1 then
            self:playMoveEffect_6_1(baseSp, cb)
        else
            self:playMoveEffect_6_2(baseSp, cb)
        end
    elseif moveId == 7 then
        if direct == 1 then
            self:playMoveEffect_7_1(baseSp, cb)
        else
            self:playMoveEffect_7_2(baseSp, cb)
        end
    else
        if cb then
            cb()
        end
    end
end

-- 轨道1的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_1_1(sp, cb)
    -- 轨道1没有起飞动画
    sp:setVisible(false)
    if cb then
        cb()
    end
end

-- 轨道1的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_1_2(sp, cb)

    G_ap("public/baseMove/baseMoveImage_1")

    local spDelayAc1 = CCDelayTime:create(0.5)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 15, "baseMove_1_down1_", {anchorCcp=ccp(0.5,0.35), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_1")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 15, "baseMove_1_down2_", {anchorCcp=ccp(0.5,0.35), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler})
end

-- 轨道2的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_2_1(sp, cb)
    G_ap("public/baseMove/baseMoveImage_2")

    local spDelayAc1 = CCDelayTime:create(1.6)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 25, "baseMove_2_up1_", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6, startIdx=5})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_2")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 25, "baseMove_2_up2_", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler, startIdx=1})
end

-- 轨道2的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_2_2(sp, cb)

    G_ap("public/baseMove/baseMoveImage_2")

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_2_down1_", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_2")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_2_down2_", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler})
end

-- 轨道3的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_3_1(sp, cb)
    G_ap("public/baseMove/baseMoveImage_3")

    local spDelayAc1 = CCDelayTime:create(1.6)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_3_upa", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6, startIdx=5})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_3")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_3_upb", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler, startIdx=1})
end

-- 轨道3的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_3_2(sp, cb)

    G_ap("public/baseMove/baseMoveImage_3")

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_3_downa", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_3")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_3_downb", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler})
end


-- 轨道4的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_4_1(sp, cb)
    G_ap("public/baseMove/baseMoveImage_4")

    local spDelayAc1 = CCDelayTime:create(1.6)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_4_upa", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6, startIdx=5})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_4")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_4_downa", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler, startIdx=1})
end

-- 轨道4的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_4_2(sp, cb)
    G_ap("public/baseMove/baseMoveImage_4") 

    local spDelayAc1 = CCDelayTime:create(1.5)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_4_upb", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_4")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_4_downb", {anchorCcp=ccp(0.5,0.3), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler})
end


-- 轨道5的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_5_1(sp, cb)
    G_ap("public/baseMove/baseMoveImage_5")

    local posX,posY = G_getPx(sp),G_getPy(sp)

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(posX,posY), 30, "baseMove_5_upa", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=10000, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_5")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(posX,posY), 30, "baseMove_5_downa", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=sp:getZOrder()-1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.6, callBack=removePlistHandler})
end

-- 轨道5的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_5_2(sp, cb)
    G_ap("public/baseMove/baseMoveImage_5")

    local posX,posY = G_getPx(sp),G_getPy(sp)

    if G_isNull(sp) == false then
        sp:setOpacity(0)
        sp:setPosition(ccp(posX,posY + 50))
        sp:setVisible(false)
    end

    local spDelayAc1 = CCDelayTime:create(2)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)

            local fadeTo = CCFadeTo:create(0.1,255)
            local moveTo = CCMoveTo:create(0.1,ccp(posX,posY))
            sp:runAction(CCSpawn:createWithTwoActions(fadeTo,moveTo))
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(posX,posY), 30, "baseMove_5_upb", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})
    G_addOneEff(sp:getParent(), ccp(posX,posY), 30, "baseMove_5_upc", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=10000, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_5")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(posX,posY), 30, "baseMove_5_downb", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=sp:getZOrder()-1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.6, callBack=removePlistHandler})
end

-- 轨道6的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_6_1(sp, cb)
    G_ap("public/baseMove/baseMoveImage_6")

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_6_up1_", {anchorCcp=ccp(0.52,0.29), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6, startIdx=1})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_6")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_6_up2_", {anchorCcp=ccp(0.52,0.29), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler, startIdx=1})
end

-- 轨道6的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_6_2(sp, cb)

    G_ap("public/baseMove/baseMoveImage_6")

    local spDelayAc1 = CCDelayTime:create(2.1)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_6_down1_", {anchorCcp=ccp(0.485,0.29), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})

    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_6_down2_", {anchorCcp=ccp(0.485,0.29), delay = 0.1, childNum=10000, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        G_rp("public/baseMove/baseMoveImage_6")
        if cb then
            cb()
        end
    end
    G_addOneEff(sp:getParent(), ccp(G_getPx(sp),G_getPy(sp)), 30, "baseMove_6_down3_", {anchorCcp=ccp(0.485,0.29), delay = 0.1, childNum=sp:getZOrder()-1, isblend=false, isOne=true, scale=1.6, callBack=removePlistHandler})
end

-- 轨道7下层特效（世界地图使用）
-- 将帧动画和透明度动作合并为一条动作，避免 G_addOneEff 的自动淡出/回收
-- 与额外透明度动作在结束帧上互相覆盖，导致下层图片短暂复显。
local baseMoveEffect7WorldOffsetY = -35

local function playMoveEffect_7_lower(parent, posX, posY, childNum, picName, cb)
    local lowerSp = G_addSp(parent, ccp(posX,posY), picName.."1.png", {noTouch=true, anchorCcp=ccp(0.5,0.3), childNum=childNum, opacity=0, scale=1.6})
    G_setBlendFunc(lowerSp, GL_SRC_ALPHA, GL_ONE)

    local frameAc = CCRepeat:create(G_getImageSequenceAnimate(picName, 1, 10, 0.1), 3)
    local opacityAc = G_getActionSequence({CCFadeIn:create(0.3), CCDelayTime:create(1.7), CCFadeOut:create(0.5)})
    local spawnAc = CCSpawn:createWithTwoActions(frameAc, opacityAc)
    local function completeHandler()
        if G_isNull(lowerSp) == false then
            -- 回收前再锁定为全透明，防止动作切换帧绘制出旧坐标的底圈。
            lowerSp:setOpacity(0)
        end
        if cb then
            cb()
        end
    end
    lowerSp:runAction(G_getActionSequence({spawnAc, CCDelayTime:create(0.01), CCCallFunc:create(completeHandler)}))
    return lowerSp
end

-- 轨道7的起飞特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_7_1(sp, cb)
    G_ap("public/baseMove/baseMoveImage_7")

    local posX,posY = G_getPx(sp),G_getPy(sp)
    local spZOrder = sp:getZOrder()
    local effectPosY = posY + baseMoveEffect7WorldOffsetY

    local spDelayAc1 = CCDelayTime:create(1.3)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(false)
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    local effectSpTb = {}
    effectSpTb[#effectSpTb+1] = G_addOneEff(sp:getParent(), ccp(posX,effectPosY), 30, "baseMove_7_up1_", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=10000, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.6})
    effectSpTb[#effectSpTb+1] = G_addOneEff(sp:getParent(), ccp(posX,effectPosY), 30, "baseMove_7_upcb_", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=spZOrder+1, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        -- 三层特效是独立动作，进入迁入回调前统一清理，避免旧坐标残留末帧。
        for _,effectSp in ipairs(effectSpTb) do
            if G_isNull(effectSp) == false then
                effectSp:stopAllActions()
                effectSp:removeFromParentAndCleanup(true)
            end
        end
        effectSpTb = {}
        G_rp("public/baseMove/baseMoveImage_7")
        if cb then
            cb()
        end
    end
    local lowerSp = playMoveEffect_7_lower(sp:getParent(), posX, effectPosY, spZOrder-1, "baseMove_7_up2_", removePlistHandler)
    effectSpTb[#effectSpTb+1] = lowerSp
end

-- 轨道7的降落特效（世界地图使用）
function baseMoveVoApi:playMoveEffect_7_2(sp, cb)
    G_ap("public/baseMove/baseMoveImage_7")

    local posX,posY = G_getPx(sp),G_getPy(sp)
    local spZOrder = sp:getZOrder()
    local effectPosY = posY + baseMoveEffect7WorldOffsetY

    -- 沿用轨道5的基地皮肤迁入方式：先位于轨道上方，再淡入落回基准点。
    if G_isNull(sp) == false then
        sp:setOpacity(0)
        sp:setPosition(ccp(posX,posY + 50))
        sp:setVisible(false)
    end

    local spDelayAc1 = CCDelayTime:create(2)
    local function setOpacityHandler1()
        if G_isNull(sp) == false then
            sp:setVisible(true)

            local fadeTo = CCFadeTo:create(0.1,255)
            local moveTo = CCMoveTo:create(0.1,ccp(posX,posY))
            sp:runAction(CCSpawn:createWithTwoActions(fadeTo,moveTo))
        end
    end
    local setOpacityFunc1 = CCCallFunc:create(setOpacityHandler1)
    local seq = G_getActionSequence({spDelayAc1, setOpacityFunc1})
    sp:runAction(seq)

    local effectSpTb = {}
    effectSpTb[#effectSpTb+1] = G_addOneEff(sp:getParent(), ccp(posX,effectPosY), 30, "baseMove_7_down1_", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=10000, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, scale=1.6})
    effectSpTb[#effectSpTb+1] = G_addOneEff(sp:getParent(), ccp(posX,effectPosY), 30, "baseMove_7_downcb_", {anchorCcp=ccp(0.5,0.3), delay=0.1, childNum=spZOrder+1, isblend=false, isOne=true, scale=1.6})

    local function removePlistHandler()
        for _,effectSp in ipairs(effectSpTb) do
            if G_isNull(effectSp) == false then
                effectSp:stopAllActions()
                effectSp:removeFromParentAndCleanup(true)
            end
        end
        effectSpTb = {}
        G_rp("public/baseMove/baseMoveImage_7")
        if cb then
            cb()
        end
    end
    local lowerSp = playMoveEffect_7_lower(sp:getParent(), posX, effectPosY, spZOrder-1, "baseMove_7_down2_", removePlistHandler)
    effectSpTb[#effectSpTb+1] = lowerSp
end
