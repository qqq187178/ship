
-- 贸易战 选择军团护航任务的奖励道具 小界面
tradeWarSelectLeaderSD=newSmallDialog:new()

function tradeWarSelectLeaderSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function tradeWarSelectLeaderSD:dispose()

end

function tradeWarSelectLeaderSD:initContent()
    
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function tradeWarSelectLeaderSD:initLayer(layer)
    local cellWidth = self.conW
    local cellHeight = 115
    local dataList = tradeWarVoApi:getAllianceMemberList()
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then
                local bgSp
                if G_checkIsSameNumber(cellData[1],playerVoApi:getUid()) == true then
                    bgSp = G_addSp(cell, ccp(cellWidth/2,cellHeight/2), "tradeWar_selfCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
                else
                    bgSp = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(514,109), {anchorCcp=ccp(0.5,0.5), childNum=1})
                end

                local params = {}
                params.posX = 20
                params.headWidth = 80
                params.posY = G_getH(bgSp)/2 + params.headWidth/2
                params.parent = bgSp
                params.pic = cellData[5]
                params.border = cellData[6] or ""
                params.add = cellData[7] or ""
                G_addPhotoCommon(params)

                G_addWrapLb(bgSp, ccp(params.posX*2+params.headWidth, params.posY), cellData[2].." "..G_LV()..cellData[4], G_getLS(20,16), 300,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=1})

                G_addWrapLb(bgSp, ccp(params.posX*2+params.headWidth, params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(cellData[3])}), G_getLS(20,16), 300,{anchorCcp=ccp(0,0),lbType="left",lbTypeV="bottom",childNum=1})

                if G_checkIsSameNumber(tradeWarVoApi:getTrainLeaderUid(), cellData[1]) == true then
                    G_addWrapLb(bgSp, ccp(G_getW(bgSp)-70, G_getH(bgSp)/2), getlocal("tradeWar_aTradeSelect"), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
                else
                    local function clickHandler(tag)
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            G_showTipsDialog(getlocal("alliance_successfulOperation"))
                            tradeWarVoApi:setTrainLeaderUid(cellData[1])
                            self:closeNew()
                        end
                    end
                    G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-70,G_getH(bgSp)/2), getlocal("dailyAnswer_tab1_btn"), "newUI_btn5.png","newUI_btn5.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3, scale=0.8})
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-20),nil)
    listTv:setPosition(0,15)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


