-- 拼单详情
acSrcxOrderDetailSD=newSmallDialog:new()

function acSrcxOrderDetailSD:new()
    local nc={
        
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acSrcxOrderDetailSD:initContent()
    local bgWidth = self.dialogWidth
    local bgHeight = self.dialogHeight
    
    -- 底图
    G_addSp(self.bgLayer, ccp(bgWidth*0.5, bgHeight-50), "acSrcx_sdBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})

    --重置刷新
    self.resetListener = function ()
        self:refresh()
    end
    if eventDispatcher:hasEventHandler("acSrcxSD.refresh", self.resetListener) == false then
        eventDispatcher:addEventListener("acSrcxSD.refresh", self.resetListener)
    end
    base:addNeedRefresh(self)

    local vo = acSrcxVoApi:getAcVo()
	local cfg = vo.acCfg
    local cellData = self.dataTb.cellData
    local itemData = cfg.itemList[tonumber(string.sub(cellData[2],2,2))][cellData[2]]
    self.itemData = itemData
    local rItem = FormatItem(itemData.r)[1]
    G_addItem(self.bgLayer, self.layerNum, ccp(20,bgHeight - 108), 80, rItem, {anchorCcp = ccp(0,0.5),isShowNum=true,touchNum=10,showFdj=true})
    local tBuyNum = tonumber(vo.orderFData[cellData[2]]) or 0
    G_addLb(self.bgLayer, ccp(140, bgHeight - 95), getlocal("acSrcx_lb1",{tBuyNum}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen}) --已拼
    if itemData.limit then
        local pBuyNum = vo.orderLimitTb[cellData[2]] or 0
        self.limitLb = G_addLb(self.bgLayer, ccp(140, bgHeight - 120), getlocal("acSrcx_lb2",{itemData.limit - pBuyNum}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)}) --限购
        if pBuyNum >= itemData.limit then
            self.limitLb:setColor(G_ColorRed)
        end
    end
    -- local cLb1 = G_addLb(self.bgLayer, ccp(140, bgHeight - 145), rItem.name, G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen}) --原价


    local function buyFunc2()
        if itemData.limit then
            local pBuyNum = vo.orderLimitTb[cellData[2]] or 0
            if itemData.limit <= pBuyNum then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage30504"), 30)
                do return end
            end
        end

        local ownGem = playerVoApi:getGems()
        if ownGem < itemData.price1 then
            local function gotoChargeFun()
                G_goToDialog("gb",self.layerNum + 2,true)
            end
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{itemData.price1}), nil, self.layerNum + 1)
            do return end
        end

        local function secondConfirmFunc(num)
            local cost = itemData.price1 * num
            if playerVoApi:getGems() < cost then
                GemsNotEnoughDialog(nil, nil, cost - playerVoApi:getGems(), self.layerNum + 2, cost)
                do return end
            end
            local function sureFunc()
                local function refreshFunc(fn, data)
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        playerVoApi:setGems(playerVoApi:getGems() - cost)
                        self:refresh()
                        eventDispatcher:dispatchEvent("acSrcx.refresh", {})
                    end
                end
                acSrcxVoApi:buy(cellData[2], num, refreshFunc)
            end
            -- local keyName = "acSrcx"
            -- local function secondTipFunc(sbFlag)
            --     local sValue=base.serverTime .. "_" .. sbFlag
            --     G_changePopFlag(keyName,sValue)
            -- end
            -- if G_isPopBoard(keyName) then
            --     G_showSecondConfirm(self.layerNum+1,true,true,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{cost}),true,sureFunc,secondTipFunc)
            -- else
            --     sureFunc()
            -- end

            G_checkGem(cost,getlocal("championshipWar_second_tip_des",{cost}),self.layerNum+1,sureFunc)

        end

        local maxNum = 100
        if itemData.limit then
            local pBuyNum = vo.orderLimitTb[cellData[2]] or 0
            maxNum = math.min(math.floor(ownGem/itemData.price1), itemData.limit - pBuyNum)
        else
            maxNum = math.min(math.floor(ownGem/itemData.price1), maxNum)
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = getlocal("tender_select_num_title")
        params.width = 600
        params.height = 500
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = secondConfirmFunc
        params.dataTb.item = rItem
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
        params.dataTb.selectMax = maxNum
        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.selMax = true
        params.dataTb.costItem = { pic = "IconGold.png", num = itemData.price1, scale = 1}
        G_showSelectNumNewSD(params)
    end
    local btnBuy, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(bgWidth-85, bgHeight - 125), getlocal("acSrcx_lb3"), "newUI_btn4.png", "newUI_btn4.png", buyFunc2, {scale=0.9, anchorCcp=ccp(0.5,0.5),fsize=G_getLS(20, 18)/0.9,touchNum=10})
    self.btn1 = btnBuy
    local costlb2 = G_addLb(self.bgLayer, ccp(btnMenu:getPositionX(), btnMenu:getPositionY()+40), itemData.price1, 20, {anchorCcp=ccp(0, 0.5)})
    G_addSp(costlb2, ccp(0, G_getH(costlb2)/2),"IconGold.png",{anchorCcp=ccp(1,0.5),childNum = 3})
    
    local dBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 65), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(self.dialogWidth-15, 135), {childNum = 1,anchorCcp = ccp(0.5,0)})
    self.timeLb = G_addWrapLb(dBg, ccp(5,G_getH(dBg)-5), getlocal("acSrcx_lb17",{self.dataTb.playerName,G_getTimeStr(math.max(cellData[3] - base.serverTime,0))}), G_getLS(20,16), 520,{anchorCcp=ccp(0, 1)})

    local ownerPicBg = G_addSp(dBg, ccp(55,55),"acSrcx_plusBg.png",{anchorCcp=ccp(0.5,0.5),childNum = 3,scale=1.2})

    -- 头像
    local params = {}
    params.posX = G_getW(ownerPicBg)/2
    params.posY = G_getH(ownerPicBg)/2
    params.headWidth = 70
    params.parent = ownerPicBg
    local picTb = self.dataTb.playerPhoto
    params.pic = picTb[1]
    params.border = picTb[2] or ""
    params.add = picTb[3] or ""
    G_addPhotoCommon(params, true)

    local lastSendMsgTime = acSrcxVoApi:getSendMsgTime()
    local sendCD = vo.acCfg["sendCD"]

    local function sendMessage()
        if self.dataTb.isSelf ~= true then
            do return end
        end
        if self.dataTb.cellData[6] then
            do return end
        end
        if lastSendMsgTime ~= nil and (base.serverTime - lastSendMsgTime) < sendCD then -- 冷却时间内
            G_showTipsDialog(getlocal("acSrcx_lb21", {lastSendMsgTime + sendCD - base.serverTime}))
            do return end
        end
        local function sendReportHandle(tag,object)
            base.lastSendTime=base.serverTime
            local channelType=tag or 1
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            local level=playerVoApi:getPlayerLevel()
            local rank=playerVoApi:getRank()
            local allianceName
            local allianceRole
            if allianceVoApi:isHasAlliance() then
                local allianceVo=allianceVoApi:getSelfAlliance()
                allianceName=allianceVo.name
                allianceRole=allianceVo.role
            end
            
            local itemCfg = cfg.itemList[tonumber(string.sub(cellData[2],2,2))][cellData[2]]
            local message=getlocal("acSrcx_lb15",{itemCfg.price2})
            local pic2 = playerVoApi:getPicOther()
            local picTb = {playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
            local params={subType=channelType,contentType=1,message=message,brType=140,srcxOrderData=cellData,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),picTb=picTb,ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),eId = self.eId}
            local aid=playerVoApi:getPlayerAid()
            if channelType==1 then
                chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
            elseif aid then
                if aid == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("allianceDomain_war_sign_no_alliance"), 30)
                    return
                end
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
            acSrcxVoApi:setSendMsgTime() -- 刷新冷却时间
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),28)
        end

        local function shareCallFunc(tag,object)
            local activeTaskVo = activityVoApi:getActivityVo("activeTask")
            if activeTaskVo and activityVoApi:isStart(activeTaskVo) then
                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.activeTask then
                        require("luascript/script/game/gamemodel/activity/acActiveTaskVoApi")
                        acActiveTaskVoApi:updateData(sData.data.activeTask) 
        
                        sendReportHandle(tag,object)
                    end
                end

                socketHelper:activeTask_share(callback) -- 活跃任务打点请求
            else
                sendReportHandle(tag,object)
            end
        end
        G_requireLua("game/scene/gamedialog/allianceDialog/allianceSmallDialog")
        allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,shareCallFunc)
        self:closeNew()
    end
    --参与者头像
    local attenderPicBg = G_addSp(dBg, ccp(165,55),"acSrcx_plusBg.png",{anchorCcp=ccp(0.5,0.5),childNum = 3,scale=1.2,callFun=sendMessage,touchNum=9, layerNum=self.layerNum})
    if self.dataTb.cellData[7] then
        local params = {}
        params.posX = G_getW(attenderPicBg)/2
        params.posY = G_getH(attenderPicBg)/2
        params.headWidth = 70
        params.parent = attenderPicBg
        local picTb = Split(self.dataTb.cellData[7],"-")
        params.pic = picTb[1]
        params.border = picTb[2] or ""
        params.add = picTb[3] or ""
        G_addPhotoCommon(params, true)
    end

    local function btnfunc1()
        if acSrcxVoApi:isRewardTime() == true then -- 领奖期
            G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
            do return end
        end
        
        if self.dataTb.isSelf == true then
            local id
            local vo = acSrcxVoApi:getAcVo()
            for k, v in pairs(vo.orderListTb) do
                if v[1] == cellData[1] then
                    id = k
                end
            end
            -- if id == nil then
            --     G_showTipsDialog(getlocal("acSrcx_lb22"))
            --     self:closeNew()
            --     do return end
            -- end
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    acSrcxVoApi:updateData(sData.data)
                    if sData.flag == true then
                        playerVoApi:setGems(playerVoApi:getGems() + itemData.price2)
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb19"), 30)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb20"), 30)
                    end
                    self:closeNew()
                end
            end
            socketHelper:srcx_cancel(id,realSwitchSubTab)
        else
            if cellData[3] < base.serverTime then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb9"), 30)
                return
            end
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    acSrcxVoApi:updateData(sData.data)

                end
            end
            local function refreshCallBack()
                playerVoApi:setGems(playerVoApi:getGems() - itemData.price2)
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:refresh()
                    self:closeNew()
                end
            end

            local function joinFunc()
                acSrcxVoApi:join(cellData[2],cellData[1], refreshCallBack)
            end
            G_checkGem(itemData.price2,getlocal("championshipWar_second_tip_des",{itemData.price2}),self.layerNum+1,joinFunc)
        end
    end
    local btnStr,btnPic1,btnPic2 = getlocal("acSrcx_lb11"),"newUI_btn4.png", "newUI_btn4.png"
    if self.dataTb.isSelf == true then
        btnStr,btnPic1,btnPic2 = getlocal("acSrcx_lb18"),"newUI_btn5.png", "newUI_btn5.png"
    end
    self.btn2 = G_addBtn(dBg, self.layerNum, ccp(G_getW(dBg)-80,45), btnStr, btnPic1,btnPic2, btnfunc1, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(20, 18)/0.9,touchNum=10,scale=0.9})
    if self.dataTb.isSelf ~= true then
        local costlb2 = G_addLb(dBg, ccp(438,90), itemData.price2, 20, {anchorCcp=ccp(0.5, 0.5)})
        G_addSp(costlb2, ccp(G_getW(costlb2),G_getH(costlb2)/2),"IconGold.png",{anchorCcp=ccp(0,0.5),childNum = 3})
    end
    if self.dataTb.cellData[6] then
        self.btn2:setEnabled(false)
    end
    
end

function acSrcxOrderDetailSD:refresh() 
    if self.limitLb then
        local vo = acSrcxVoApi:getAcVo()
	    local cfg = vo.acCfg
        local cellData = self.dataTb.cellData
        local pBuyNum = vo.orderLimitTb[cellData[2]] or 0
        local itemData = cfg.itemList[tonumber(string.sub(cellData[2],2,2))][cellData[2]]
        self.limitLb:setString(getlocal("acSrcx_lb2",{itemData.limit - pBuyNum}))
        if itemData.limit <= pBuyNum then
            self.btn1:setEnabled(false)
            if self.dataTb.isSelf ~= true then
                self.btn2:setEnabled(false)
            end
            self.limitLb:setColor(G_ColorRed)
        end
    end
end

function acSrcxOrderDetailSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    if self.resetListener then
        eventDispatcher:removeEventListener("acSrcxSD.refresh", self.resetListener)
        self.resetListener = nil
    end
    eventDispatcher:dispatchEvent("acSrcx.refresh", {})
end

function acSrcxOrderDetailSD:tick() 
    if self.timeLb then
        local cellData = self.dataTb.cellData
        self.timeLb:setString(getlocal("acSrcx_lb17",{self.dataTb.playerName,G_getTimeStr(math.max(cellData[3] - base.serverTime,0))}))
    end
end