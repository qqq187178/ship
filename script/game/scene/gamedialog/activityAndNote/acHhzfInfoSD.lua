acHhzfInfoSD=newSmallDialog:new()

function acHhzfInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acHhzf_info")
    return nc
end

function acHhzfInfoSD:dispose()
    G_rp("public/acHhzf_info")
end

function newSmallDialog:initOtherParams(params)
    self.infoTb = {1,2,3,4,5,6,7,8,9,10}
end

function acHhzfInfoSD:getCellH()
    if self.curPage==SizeOfTable(self.infoTb) then
        return G_getLS(self.dialogHeight-70, 900)
    else
        return self.dialogHeight-70
    end
end

function acHhzfInfoSD:initContent()
    self.curPage = 1
    local function eventHandler(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(self.dialogWidth, self:getCellH())
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local cfg = acHhzfVoApi:getCfg()
            local info = self.infoTb[self.curPage]
            local cellH = self:getCellH()
            if self.curPage == SizeOfTable(self.infoTb) then
                local sy = cellH - 20
                local parmTb = {}
                for i=1,7 do
                    if i==1 then
                        parmTb = {cfg.joinLimit, cfg.signupDeadline/60}
                    end
                    local descLb = G_addWrapLb(cell, ccp(10, sy), getlocal("activity_hhzf_tab2_info"..i, parmTb), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0, 1), lbType="left"})
                    sy = sy - G_getH(descLb)-5
                end
            else
                local imgSp = G_addSp(cell,ccp(self.dialogWidth*0.5, self:getCellH()),"ac_hhzf_fight_info"..self.curPage..".png",{anchorCcp=ccp(0.5,1)})
                local parmTb = {}
                if self.curPage==9 then
                    parmTb={cfg.bulidUnlockTime/60}
                end
                if self.curPage==2 then
                    G_addWrapLb(cell, ccp(self.dialogWidth*0.5-100, cellH-60), getlocal("activity_tankjianianhua_Consume"), G_getLS(20,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=9})
                    G_addWrapLb(cell, ccp(self.dialogWidth*0.5+90, cellH-60), getlocal("code_gift"), G_getLS(20,18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=9})
                end
                G_addWrapLb(cell, ccp(10, 135), getlocal("activity_hhzf_info"..self.curPage, parmTb), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0, 0.5), lbType="center"})
            end

            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local function callback(...)
        return eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    rewardTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, self.dialogHeight-70), nil)
    rewardTv:setPosition(0,20)
    rewardTv:setAnchorPoint(ccp(0,0))
    rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.bgLayer:addChild(rewardTv, 2)
    rewardTv:setMaxDisToBottomOrTop(50)
    self.tv = rewardTv

    local arrowLeft
    local arrowRight
    local function leftFun()
        arrowLeft:setVisible(true)
        arrowRight:setVisible(true)
        self.curPage = self.curPage - 1
        if self.curPage <= 1 then
            self.curPage = 1
            arrowLeft:setVisible(false)
        end
        self.tv:reloadData()
    end
    arrowLeft = LuaCCSprite:createWithSpriteFrameName("ac_hhzf_ui_arrow_up.png",leftFun)
    arrowLeft:setTouchPriority(-(self.layerNum-1)*20-6)
    arrowLeft:setRotation(-90)
    arrowLeft:setAnchorPoint(ccp(0,0.5))
    arrowLeft:setPosition(-15,self.dialogHeight*0.5)
    self.bgLayer:addChild(arrowLeft,2)
    arrowLeft:setVisible(false)

    local function rightFun()
        arrowLeft:setVisible(true)
        arrowRight:setVisible(true)
        self.curPage = self.curPage + 1
        if self.curPage >= SizeOfTable(self.infoTb) then
            self.curPage = SizeOfTable(self.infoTb)
            arrowRight:setVisible(false)
        end
        self.tv:reloadData()
    end
    arrowRight = LuaCCSprite:createWithSpriteFrameName("ac_hhzf_ui_arrow_up.png",rightFun)
    arrowRight:setTouchPriority(-(self.layerNum-1)*20-6)
    arrowRight:setRotation(90)
    arrowRight:setAnchorPoint(ccp(1,0.5))
    arrowRight:setPosition(self.dialogWidth+15,arrowLeft:getPositionY())
    self.bgLayer:addChild(arrowRight,2)
end