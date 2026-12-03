acFkndSelectRewardSD=newSmallDialog:new()

function acFkndSelectRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFkndSelectRewardSD:dispose()

end

function acFkndSelectRewardSD:initOtherParams(params)
    if params and params.selectCallBack then
        self.selectCallBack = params.selectCallBack
    end
end

function acFkndSelectRewardSD:initContent(layer)
    local vo = acFkndVoApi:getAcVo()
    local dataList = {}
    self.selectIdx = vo.selectRdIdx
    for k,v in pairs(vo.acCfg.choose) do
        table.insert(dataList, FormatItem(v)[1])
    end

    local listTv
    local bannerSp = G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH), "acFknd_selectBanner.png", {anchorCcp=ccp(0.5, 1)})
    local selectSp = G_addSp(bannerSp, ccp(0,0), "acFknd_selectSp.png", {anchorCcp=ccp(0.5,0.5), childNum=5, opacity=0})
    local iw = 80
    local space = 20
    for i=1,5 do
        local sx = 20 + iw*(i-0.5) + space*(i-1)
        local sy = G_getH(bannerSp)*0.5
        local rd = FormatItem(vo.acCfg.choose[i])[1]
        G_addItem(bannerSp, self.layerNum, ccp(sx,sy), 80, rd, {showFdj=true, touchNum=3, callFun=function()
                local showInfo = self.selectIdx == i
                self.selectIdx = i
                selectSp:setOpacity(255)
                selectSp:setPosition(sx, sy)
                if listTv then
                    listTv:reloadData()
                end
                return showInfo
            end, anchorCcp=ccp(0.5,0.5), isShowNum=true})
        if self.selectIdx==i then
            selectSp:setOpacity(255)
            selectSp:setPosition(sx, sy)
        end
    end
    
    local rdBw = 524
    local rdBh = 343
    local rdTbBkg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,G_getPy(bannerSp)-G_getH(bannerSp)-10), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(rdBw, rdBh), {anchorCcp=ccp(0.5,1), childNum=0})
    local titleSp = G_addSp(rdTbBkg, ccp(G_getW(rdTbBkg)*0.5, G_getH(rdTbBkg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=2})
    G_addLb(titleSp, G_getC(titleSp), getlocal("acFknd_selectRd_title_fd"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
    
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(rdBw, rdBh-60)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if self.selectIdx then
                local iw = 90
                local space = 30
                local rdTb = FormatItem(vo.acCfg["p"..self.selectIdx], true, true)
                for i=1,4 do
                    for j=0,1 do
                        local idx = 4*j+i
                        local sx = 30 + iw*(i-0.5) + space*(i-1)
                        local sy = rdBh-60-30-iw*(j+0.5) - space*j
                        G_addItem(cell, self.layerNum, ccp(sx,sy), 90, rdTb[idx], {showFdj=true, touchNum=3, anchorCcp=ccp(0.5,0.5), isShowNum=true})
                    end
                end
            else
                G_addWrapLb(cell, ccp(10, (rdBh-60)*0.5), getlocal("acFknd_noSelectRd"), G_getLS(20,16), rdBw-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", fColor=ccc3(118,125,135)})
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(rdBw,rdBh-60),nil)
    listTv:setPosition(0,30)
    -- listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    -- listTv:setMaxDisToBottomOrTop(0)
    rdTbBkg:addChild(listTv,1)

    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.selectIdx==nil or self.selectIdx<1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acFknd_selectBigTips"),30)
            return
        end

        local costGem = 0
        if vo.isStart==true and acFkndVoApi:isGetBig()==false then
            costGem = acFkndVoApi:getResetRdCost()
        end
        
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.fknd then
                acFkndVoApi:updateData(sData.data.fknd)
                local vo = acFkndVoApi:getAcVo()
                acFkndVoApi:setReportTb(sData.data.report)
                if vo.isStart==false then
                    acFkndVoApi:showSelectBLSD(self.layerNum, self.selectCallBack)
                else
                    self.selectCallBack()
                end
                playerVoApi:setGems(playerVoApi:getGems()-costGem)
                self:close()
            end
        end
        
        local function buyFun()
            socketHelper:fknd_checkpool(self.selectIdx, costGem, requestCallBack)
        end
        if costGem>0 then
            G_checkGem(costGem,getlocal("acFknd_resetTips",{costGem}),self.layerNum+1,buyFun)
        else
            buyFun()
        end
    end
    if vo.selectRdIdx==nil then
        G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.5, 68), getlocal("acFknd_selectRd"), "newUI_btn6.png","newUI_btn6.png", confirm, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
        G_addWrapLb(self.contentBg, ccp(10,25), getlocal("acFknd_selectRd_desc"), G_getLS(20,16), self.conW-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", fColor=ccc3(227,139,105)})
    elseif vo.isStart==true then
        if acFkndVoApi:isGetBig()==true then
            G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.5, 68), getlocal("acFknd_resetRd"), "newUI_btn4.png","newUI_btn4.png", confirm, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
            G_addLb(self.contentBg, ccp(self.conW*0.5, 105), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
            G_addWrapLb(self.contentBg, ccp(10,25), getlocal("acFknd_resetRd_desc2"), G_getLS(20,16), self.conW-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", fColor=ccc3(227,139,105)})
        else
            local btn = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW*0.5, 68), getlocal("acFknd_resetRd"), "newUI_btn4.png","newUI_btn4.png", confirm, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
            local gemIcon=G_addSp(self.contentBg, ccp(self.conW*0.5, 105), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=2})
            local gemLb=G_addLb(self.contentBg, ccp(self.conW*0.5, 105), acFkndVoApi:getResetRdCost(), 25, {anchorCcp=ccp(0,0.5), childNum=2})
            if playerVoApi:getGems()<acFkndVoApi:getResetRdCost() then
                gemLb:setColor(G_ColorRed)
                btn:setEnabled(false)
            end
            G_addWrapLb(self.contentBg, ccp(10,25), getlocal("acFknd_resetRd_desc1"), G_getLS(20,16), self.conW-20, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", fColor=ccc3(227,139,105)})
        end
    end
    
end


