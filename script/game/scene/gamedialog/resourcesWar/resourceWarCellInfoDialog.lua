resourceWarCellInfoDialog={

}

function resourceWarCellInfoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bgLayer=nil
    self.closeBtn=nil

    self.tv = nil
    self.slotId=nil
    self.tankTb=nil
    self.messageTb=nil
    self.cellHeightTb=nil
    self.output=nil
    self.txtSize=G_t5
    self.resTb=nil
    self.timeNum=0
    return nc;

end

function resourceWarCellInfoDialog:init(layerNum,cellVo,mInfo)
    self.layerNum=layerNum+1
    self.cellVo=cellVo
    self.mInfo=mInfo

    local function tmpFunc()
    
    end
    
    self.thisW=580
    self.thisH=550
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(self.thisW,self.thisH)
    self.bgLayer:setContentSize(rect)
    self.bgLayer:ignoreAnchorPointForPosition(false)
    self.bgLayer:setAnchorPoint(CCPointMake(0.5,0.5))
    self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(self.thisW*0.5, self.thisH*0.5)
    self.bgLayer:addChild(touchDialogBg, 1)

    G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_common_smallBg.png", CCRect(134, 100, 2, 1), CCSizeMake(self.thisW,self.thisH), {anchorCcp=ccp(0,0)} )

    local colorStr=getlocal("plane2_color_"..self.cellVo.quality)
    local titleLb = GetTTFLabel(getlocal("resourceWar_res_info_title",{colorStr}), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_ColorGreen)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)

    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn,3)
    
    sceneGame:addChild(self.bgLayer,layerNum)
    table.insert(base.commonDialogOpened_WeakTb,self)

    local cellH=self.thisH-50
    local cellCfg=self.cellVo.cfg
    local rd=FormatItem(cellCfg.reward)[1]
    local kNameStr=getlocal("resourceWar_res_name", {rd.name})
    local ctimeStr=tonumber(cellCfg.collectTime)
    local tstr="s"
    if ctimeStr>=3600 then
        ctimeStr=ctimeStr/3600
        tstr="h"
    elseif ctimeStr>=60 then
        ctimeStr=ctimeStr/60
        tstr="m"
    end
    local isjcq=resourcesWarVoApi:isjcq()
    local color=isjcq and G_ColorRed
    local st=mInfo and mInfo[4] and tonumber(mInfo[4])
    local dnum=resourcesWarVoApi:getBaseNum(st, base.serverTime)
    local kDescStr=getlocal("resourceWar_res_desc", {ctimeStr, tstr, rd.num*dnum, rd.name})
    -- resourcesWarCellVoApi:getCellSp(self.cellVo.cfg, self.bgLayer, ccp(20, cellH-66), ccp(0,0.5))
    G_addSp(self.bgLayer, ccp(20, cellH-20), "blueBg.png", {anchorCcp=ccp(0,1)})
    local iconSp=G_addSp(self.bgLayer, ccp(20, cellH-20), rd.pic, {anchorCcp=ccp(0,1)})
    iconSp:setScale(100/G_getW(iconSp))
    local mapIdx=resourcesWarVoApi:getVo().curMapIdx
    G_addLb(self.bgLayer, ccp(135, cellH-35), getlocal("resourceWar_res_lb1", {mapIdx, self.cellVo.hNum, self.cellVo.lNum}), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})
    local lb=G_addWrapLb(self.bgLayer, ccp(135, cellH-95), kNameStr, G_getLS(22,16), 360, {anchorCcp=ccp(0,0.5), fColor=G_ColorGreen})
    if isjcq==true then
        G_addLb(self.bgLayer, ccp(135, cellH-66), getlocal("resourceWar_res_lb6"), G_getLS(22,18), {anchorCcp=ccp(0,0.5), fColor=G_ColorRed})
    end
    local lb=G_addWrapLb(self.bgLayer, ccp(20, cellH-160), kDescStr, G_getLS(22,16), self.thisW-50, {anchorCcp=ccp(0,0), fColor=color})
    -- G_addSp(self.bgLayer, ccp(G_getPx(lb)+G_getW(lb)*0.5, cellH-150), rd.pic, {anchorCcp=ccp(0,0.5), scale=0.3})
    

    G_addSp(self.bgLayer, ccp(self.thisW*0.5, 260), "ac_common_rd_title_bkg2.png", {anchorCcp=ccp(0.5,0.5), scaleX=2, scaleY=0.8})
    local attName=""
    local attNum=0
    local attState=0
    local stateStr=getlocal("resourceWar_lb17")
    if mInfo==nil then
        stateStr=getlocal("resourceWar_lb26")
        attName=getlocal("resourceWar_lb19")
        attNum=getlocal("resourceWar_lb19")
        attState=0
    elseif mInfo[1]=="npc" then
        -- local cfg=resourceFightCfg.npcList[mInfo[2]]
        attName=getlocal("resourceWar_npc_name"..self.cellVo.quality)
        attNum=FormatNumber(self.cellVo.cfg.fightPower)
        attState=0
    else
        -- 服务器,玩家名,战力,是否在保护状态,距保护结束时间
        attName=mInfo[2]
        attNum=FormatNumber(mInfo[3])
        attState=mInfo[6]

        if tonumber(mInfo[4]) then
            local stStr=GetTimeStr(base.serverTime-tonumber(mInfo[4]))
            G_addLb(self.bgLayer, ccp(self.thisW*0.5, 155), getlocal("resourceWar_lb43",{stStr}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorGreen})
        end
    end
    if attState==1 then
        base:addNeedRefresh(self)
        stateStr=getlocal("resourceWar_lb18", {G_getTimeStr(tonumber(mInfo[7]))})
    end
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, 260), getlocal("resourceWar_res_lb5"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, 225), getlocal("resourceWar_res_lb2",{attName}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=self:isMe() and G_ColorEquipGreen})
    G_addLb(self.bgLayer, ccp(self.thisW*0.5, 190), getlocal("resourceWar_res_lb3",{attNum}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorGreen})

    self.timeLb=G_addLb(self.bgLayer, ccp(self.thisW*0.5, 120), getlocal("resourceWar_res_lb4",{stateStr}), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorGreen}) 
    
    local costOne=resourceFightCfg.investigateCost
    local function showZCInfo()
        self:close()

        local function zcCallFun(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                resourcesWarVoApi:updateData(sData.data.resourceFight) 

                -- self:close()
                require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarZCInfoDialog"
                local tankInfo = resourceWarZCInfoDialog:new()
                tankInfo:init(self.layerNum, self.cellVo, sData.data.resourceFight)
                resourcesWarVoApi:refreshMap()
                playerVoApi:setGems(playerVoApi:getGems()-costOne)
            end
        end
        local mid=resourcesWarVoApi:getVo().curMapIdx
        socketHelper:resourceWar_detail(mid, self.cellVo.id, zcCallFun)
    end
    local function zcFun()
        print("zcFun")
        if resourcesWarVoApi:canAtt() then
            G_checkGem(costOne,getlocal("ac_ainlt_lb2",{costOne}),self.layerNum,showZCInfo)
        end
    end

    local isMe,midx=self:isMe()
    local function cheFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.resourceFight then
                resourcesWarVoApi:updateData(sData.data.resourceFight)

                if sData.data.resourceFight.reward then
                    FormatItem2(sData.data.resourceFight.reward, true, true)
                end
                self:close()
                resourcesWarVoApi:refreshMap()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("resourceWar_lb25"),30)
            end
        end

        local function sureFun()
            socketHelper:resourceWar_quit(midx, realSwitchSubTab)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("resourceWar_lb30"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end

    local function attFun()
        self:close()
        local function goFight(fn, data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                resourcesWarVoApi:updateData(sData.data.resourceFight)

                local p=sData.data.report.p and sData.data.report.p[1]
                if p and p[1] and p[1]=="npc" then
                    -- local cfg=resourceFightCfg.npcList[p[1]]
                    sData.data.report.p[1][1]=getlocal("resourceWar_npc_name"..self.cellVo.quality)
                    sData.data.report.p[1][2]="100"
                end

                resourcesWarVoApi:refreshMap()

                local rd=sData.data.resourceFight.reward
                if rd then
                    FormatItem2(rd,true)
                end

                battleScene:initData(sData)
            end
        end
        
        local attState=resourcesWarVoApi:curAttTroopsNum(self.cellVo.id)
        if attState==nil then
            local troopsTb=resourcesWarVoApi:getVo().tInfoTb
            local idx=1
            for k,v in pairs(troopsTb) do
                if v and v[1]==nil then
                    idx=k
                    break
                end
            end
            local function fightFun(parmTb)
                parmTb.m=resourcesWarVoApi:getVo().curMapIdx
                parmTb.i=self.cellVo.id
                parmTb.troopType = G_FIGHT_TYPE_rewourceWar1+idx-1
                socketHelper:resourceWar_battle(parmTb, goFight)
            end
            GF_showSetTankDialog(self.layerNum+1, G_FIGHT_TYPE_rewourceWar1+idx-1, {fightFun=fightFun})
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal(attState),30)
        end
    end

    local function troopsInfoFun()
        self:close()
        local tInfoTb=resourcesWarVoApi:getVo().tInfoTb
        if tInfoTb[midx][1] then
            require "luascript/script/game/scene/gamedialog/resourcesWar/resourceWarTroopsInfoDialog"
            local tankInfo = resourceWarTroopsInfoDialog:new()

            tankInfo:init(tInfoTb[midx],self.layerNum, midx)
        end
    end

    if isMe==false then
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, G_troopsBtnY), getlocal("resourceWar_lb14"), G_UI_Btn5, G_UI_Btn5, zcFun, {anchorCcp=ccp(0.5,0.5), touchNum=5})
        G_addSp(self.bgLayer, ccp(self.thisW*0.25-10, G_textY), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        G_addLb(self.bgLayer, ccp(self.thisW*0.25-10, G_textY), costOne, G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, G_troopsBtnY), getlocal("resourceWar_lb15"), G_UI_Btn4, G_UI_Btn4, attFun, {anchorCcp=ccp(0.5,0.5), touchNum=5, enabled=attState==0})
    else
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, G_troopsBtnY), getlocal("aiTroops_tab2"), G_UI_Btn5, G_UI_Btn5, troopsInfoFun, {anchorCcp=ccp(0.5,0.5), touchNum=5})
        G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, G_troopsBtnY), getlocal("resourceWar_lb12"), G_UI_Btn5, G_UI_Btn5, cheFun, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    end
end

function resourceWarCellInfoDialog:isMe()
    local vo=resourcesWarVoApi:getVo()
    local curMapIdx=vo.curMapIdx
    local tInfoTb=vo.tInfoTb
    for i=1,3 do
        local mapIdx=tInfoTb[i][1]
        local cellIdx=tInfoTb[i][2]
        if mapIdx==curMapIdx and cellIdx==self.cellVo.id then
            return true, i
        end
    end
    return false
end

function resourceWarCellInfoDialog:tick()
    self.timeNum=self.timeNum+1
    if self.mInfo[6]==1 and self.mInfo[7] then
        local time=math.max(tonumber(self.mInfo[7])-self.timeNum, 0)
        if time<1 then
            base:removeFromNeedRefresh(self)
            self.timeLb:setString("")
        else
            local stateStr=getlocal("resourceWar_lb18", {G_getTimeStr(time)})
            self.timeLb:setString(getlocal("resourceWar_res_lb4",{stateStr}))
        end
    end
end

function resourceWarCellInfoDialog:close()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self:dispose()
end
function resourceWarCellInfoDialog:dispose()
    base:removeFromNeedRefresh(self)
    self.bgLayer=nil
    self.closeBtn=nil
    self.timeNum=0
    self.tv = nil
    self.slotId=nil
    self.tankTb=nil
    self.messageTb=nil
    self.cellHeightTb=nil
    self.output=nil
    self.txtSize=nil
    self.resTb=nil
end
