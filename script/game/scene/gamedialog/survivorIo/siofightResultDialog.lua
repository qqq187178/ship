siofightResultDialog=newSmallDialog:new()

function siofightResultDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.selectglIndex = 1
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.rateLbArr = {}

    G_ap("public/sio/zjdmxFightUI")
    G_ap("public/acLhlj/acLhljImage1")
    return nc
end

function siofightResultDialog:dispose()
    G_rp("public/sio/zjdmxFightUI")
    G_rp("public/acLhlj/acLhljImage1")
    if self.isWin == 1 then
        G_rj("public/acLhlj/lhlj_battle_result_bg1.png")
    else
        G_rj("public/acLhlj/lhlj_battle_result_bg2.png")
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function siofightResultDialog:initOtherParams(params)
    self.isWin = params.isWin or 2
    self.chapterId = params.chapterId
    self.killNum = params.killNum
    self.isSd = params.isSd
end

function siofightResultDialog:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self:close()
        if self.isSd then
            return
        end
        sioFightVoApi:closeFightScene()
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "zjdmx_fight_mainUI_pauseBtn.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {callFun = closeFunc,opacity = 0,layerNum = self.layerNum ,anchorCcp = ccp(0,0)})


    local title_str = self.isWin == 1 and "lhlj_battle_result_title1.png" or "lhlj_battle_result_title2.png"
    local bg_str = self.isWin == 1 and "public/acLhlj/lhlj_battle_result_bg1.png" or "public/acLhlj/lhlj_battle_result_bg2.png"
    local tips_str = self.isWin == 1 and getlocal("ac_bsky_get_title") or getlocal("activity_fightRank_typeDes")

    if self.isWin == 1 then
        title_str = "ac_lhlj_barena_win_"..G_getLS("cn","en")..".png"
    else
         title_str = "ac_lhlj_barena_lose_"..G_getLS("cn","en")..".png"
    end

    local bg = G_addSp_noPlist(self.bgLayer, bg_str, ccp(G_SW /2,G_SH - 160), {anchorCcp=ccp(0.5,1)})
    self.bg = bg
    if self.isWin~=1 then
        bg:setOpacity(0)
    end
    local sy = G_getH(bg) - (self.isWin==1 and 97 or 100)
    G_addSp(self.bg,ccp(G_SW / 2,sy),title_str,{anchorCcp = ccp(0.5,1)})

    sy = sy - 180
    local titleBg = G_addSp(self.bg,ccp(G_SW*0.5,sy),"zjdmx_fight_result_qyBkg.png",{anchorCcp = ccp(0.5,1)})
    G_addLb(titleBg,G_getC(titleBg),getlocal("zjdmx_fight_result_desc1", {self.chapterId}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    sy = sy - 100
    if self.killNum then
        local descBkg = G_addSp(bg,ccp(G_SW*0.5,sy),"zjdmx_fight_result_descBkg.png",{anchorCcp = ccp(0.5,1)})
        G_addLb(descBkg,G_getC(descBkg),getlocal("zjdmx_fight_result_desc2", {self.killNum or 0}),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    sy = sy - 80
    if self.isWin == 1 then
        local descBkg = G_addSp(bg,ccp(G_SW*0.5,sy),"zjdmx_fight_result_line.png",{anchorCcp = ccp(0.5,1)})
        G_addLb(descBkg,G_getC(descBkg),getlocal("ac_bsky_get_title"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end
    
    sy = sy -100
    if self.isWin == 1 then
        self:initWinView(sy)
    end

    local clickLb = G_addArrowPrompt(self.bg, nil, -100)
end

function siofightResultDialog:initWinView(posY)
    self.reward = zjdmxVoApi:getChapterReward(self.chapterId)
    local temp = {}
    if SizeOfTable(self.reward) <= 0 then
        return
    end

    local function sortFunc(data)
        local sub = 1
        local idx = 1
        for key, value in ipairs(data) do       --组装成4个一组
            if not temp[sub] then
                temp[sub] = {}
            end
            table.insert(temp[sub],value)
            idx = idx + 1
            if idx > 4 then
                idx = 1
                sub = sub + 1
            end
        end
    end
    sortFunc(self.reward)
    self.reward = temp

    if SizeOfTable(self.reward) <= 1 then
        local itemW1 = 85
        local midW1 = 58
        local num  = SizeOfTable(self.reward[1])
        local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,self.dialogWidth / 2,num)
        for k,v in pairs(self.reward[1]) do
            G_addItem(self.bg,self.layerNum,ccp(posXTb[k],posY),85,v,{anchorCcp = ccp(0.5,0.5), isShowNum=true})
        end
    else
        local function callBack(...)
            return self:eventHandler1(...)
        end
        local hd1= LuaEventHandler:createHandler(callBack)
        self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(514,275),nil)
        self.tv1:setPosition(ccp(64,66))
        self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.bg:addChild(self.tv1,1)
    end
end

function siofightResultDialog:showRewardList()
    
end

function siofightResultDialog:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.reward) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(514,154)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.reward[idx + 1]
        if cellData then
            -- local cfg = {lhlj={{p2=1,index=1},{p2=1,index=2},{p2=1,index=3},{p2=1,index=4}}}
            -- local rd = FormatItem(cfg,nil,true)
            for k,v in pairs(cellData) do
                local x = (k - 1) * (85 + 58)
                G_addItem(cell,self.layerNum,ccp(x,154),85,v,{anchorCcp = ccp(0,1)})
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    end
end






