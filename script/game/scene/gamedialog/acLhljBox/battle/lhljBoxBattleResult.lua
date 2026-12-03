lhljBoxBattleResult=newSmallDialog:new()

function lhljBoxBattleResult:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    self.selectglIndex = 1
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.rateLbArr = {}
	return nc
end

function lhljBoxBattleResult:initOtherParams(params)
    self.isWin = params.isWin or 2
end

function lhljBoxBattleResult:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self:closeNew()
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {callFun = closeFunc,opacity = 0,layerNum = self.layerNum ,anchorCcp = ccp(0,0)})
  

    self.cfg = acLhljBoxVoApi:getCfg()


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
    
    local tx = self.isWin == 1 and 97 or 14

    local titleBg = G_addSp(bg,ccp(G_SW / 2,G_getH(bg) - tx),title_str,{anchorCcp = ccp(0.5,1)})
    
    local gxhd = G_addWrapLb(self.bg,ccp(G_SW / 2,G_getH(self.bg) - 273),tips_str,G_getLS(20,16),G_SW,{anchorCcp=ccp(0.5,0.5), lbType="center"})
    if self.isWin == 1 then
        self:initWinView()
    else
        self:initFailView()
    end

    local clickLb = G_addArrowPrompt(self.bg, nil, -100)
end

function lhljBoxBattleResult:initWinView()
    local temp = {}
    local reward = FormatItem(self.dataTb.reward,nil,true) or {}

    if SizeOfTable(reward) <= 0 then
        return
    end

    local function sortFunc(data)
		local sub = 1
		local idx = 1
		for key, value in ipairs(data) do		--组装成4个一组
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
    sortFunc(reward)
    self.reward = temp

    if SizeOfTable(self.reward) <= 1 then
        self:showRewardList()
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

function lhljBoxBattleResult:showRewardList()
    local itemW1 = 85
    local midW1 = 58
    local num  = SizeOfTable(self.reward[1])
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,self.dialogWidth / 2,num)
    local cfg = {lhlj={{p2=1,index=1},{p2=1,index=2},{p2=1,index=3},{p2=1,index=4}}}
    for k,v in pairs(self.reward[1]) do
        G_addItem(self.bg,self.layerNum,ccp(posXTb[k],G_getH(self.bg) / 2 - 100),85,v,{islhlj=true,anchorCcp = ccp(0.5,0.5)})
    end
end

function lhljBoxBattleResult:eventHandler1(handler,fn,idx,cel)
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
                local ct_cost = G_addItem(cell,self.layerNum,ccp(x,154),85,v,{islhlj=true,anchorCcp = ccp(0,1)})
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

function lhljBoxBattleResult:initFailView()
    self.reward2 = acLhljBoxVoApi:getPowerUpCfg()
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(545,309),nil)
    self.tv2:setPosition(ccp(47,47))
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.bg:addChild(self.tv2,1)
end


function lhljBoxBattleResult:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.reward2) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(545,107)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cellFunc = function(cell,t2, tag)
            acLhljBoxVoApi:getPowerUpJump(tag,self.layerNum)
            self:closeNew()
        end

        local cell=CCTableViewCell:new()
        cell:autorelease()
        local k = idx + 1
        local cellData = self.reward2[idx + 1]
        local xarr = {28,37,30}
        if cellData then
            local bg = G_addSp(cell,ccp(0,107),"lhlj_battle_lose_lf.png",{tag = k,layerNum = self.layerNum,callFun = cellFunc,anchorCcp = ccp(0,1)})
            local icon = G_addSp(cell,ccp(xarr[k],G_getH(bg) / 2 + 12),cellData.icon,{anchorCcp = ccp(0,0.5)})
            local name = G_addWrapLb(bg,ccp(140,G_getH(bg) / 2),cellData.name,G_getLS(18,16),300,{ccc3(186,212,222),anchorCcp=ccp(0,0.5), lbType="left"})
            local qw_lb = G_addWrapLb(bg,ccp(G_getW(bg)- 80,G_getH(bg) / 2),getlocal("ac_zjzb_lb8"),G_getLS(18,16),300,{anchorCcp=ccp(1,0.5), lbType="right"})
            local arrow = G_addSp(bg,ccp(G_getW(bg)- 30,45.5),"lhlj_battle_lose_arrow.png",{anchorCcp = ccp(0.5,0.5)})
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

function lhljBoxBattleResult:dispose()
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




