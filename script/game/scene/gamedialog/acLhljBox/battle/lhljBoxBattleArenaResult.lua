lhljBoxBattleArenaResult=newSmallDialog:new()

function lhljBoxBattleArenaResult:new()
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

function lhljBoxBattleArenaResult:initOtherParams(params)
    self.isWin = params.isWin or 2
end

function lhljBoxBattleArenaResult:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    self.points = self.dataTb.points or {}

    local closeFunc = function()
        -- eventDispatcher:dispatchEvent("LhljBox.message", {type = "arena.changedList"})
        self:closeNew()
    end

    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(G_SW,G_SH), {callFun = closeFunc,opacity = 0,layerNum = self.layerNum ,anchorCcp = ccp(0,0)})
  

    self.cfg = acLhljBoxVoApi:getCfg()


    local title_str = self.isWin == 1 and "ac_lhlj_barena_win_cn.png" or "ac_lhlj_barena_lose_cn.png"
    local bg_str = self.isWin == 1 and "public/acLhlj/ac_lhlj_b_arena_win_bg.png" or "public/acLhlj/ac_lhlj_b_arena_lose_bg.png"
    
    local by = self.isWin == 1 and 160 or 101

    if self.isWin == 1 then
        title_str = "ac_lhlj_barena_win_"..G_getLS("cn","en")..".png"
    else
         title_str = "ac_lhlj_barena_lose_"..G_getLS("cn","en")..".png"
    end

    local bg = G_addSp_noPlist(self.bgLayer, bg_str, ccp(G_SW /2,G_SH - by), {anchorCcp=ccp(0.5,1)})
    self.bg = bg
    
    local tx = self.isWin == 1 and 87 or 13

    local titleBg = G_addSp(bg,ccp(G_SW / 2,G_getH(bg) - tx),title_str,{anchorCcp = ccp(0.5,1)})

    local vs = G_addSp(self.bg,ccp(G_SW / 2 - 10,G_getH(self.bg) - 226),"ac_lhlj_barena_vs.png",{anchorCcp = ccp(0.5,1)})

    self:createPlayerPhoto(self.points[1],1)
    self:createPlayerPhoto(self.points[2],2)

    if self.isWin == 1 then
        self:initWinView()
    else
        self:initFailView()
    end

    local clickLb = G_addArrowPrompt(self.bg, nil, -100)
end

function lhljBoxBattleArenaResult:initWinView()

    local sj = G_addSp(self.bg,ccp(G_SW / 2,22),"ac_lhlj_barena_sj.png",{anchorCcp = ccp(0.5,0)})
    local line = G_addSp(self.bg,ccp(G_SW / 2,207),"ac_lhlj_barena_jlx.png",{anchorCcp = ccp(0.5,0)})
    local qw_lb = G_addWrapLb(self.bg,ccp(G_SW / 2,214),getlocal("award"),G_getLS(16,16),300,{anchorCcp=ccp(0.5,0.5), lbType="center"})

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
        self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(524,176),nil)
        self.tv1:setPosition(ccp(59,30))
        self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.bg:addChild(self.tv1,1)
    end
end

function lhljBoxBattleArenaResult:createPlayerPhoto(player,type)
     --创建头像 我方
     local headW = 88
     local mw = headW * 0.5
     local xArr = {162,385}
     local headPic, headFramePic = player[4] or headCfg.default, player[5] or headFrameCfg.default
    --  local wf_photoSp = crazytankVoApi:createPlayerHead(headPic, headFramePic)
    --  wf_photoSp:setScale(88 / G_getW(wf_photoSp))
    --  wf_photoSp:setAnchorPoint(ccp(0.5, 0.5))
    --  wf_photoSp:setPosition(ccp(xArr[type] + mw, G_getH(self.bg) - 257 - mw))
    --  self.bg:addChild(wf_photoSp)

     local params = {}
     params.posX = xArr[type] + mw
     params.posY = G_getH(self.bg) - 257 - mw
     params.headWidth = headW
     params.parent = self.bg
     params.pic = headPic
     params.border = headFramePic
     params.add = ""
     local wf_photoSp = G_addPhotoCommon(params, true, 1, function() end)

     local beforeScore, diffScore = player[7] or 0, player[11] or 0
     local name = player[3]
     if name == nil or name == "" then
        name = acLhljBoxVoApi:getPvpAIPlayerInfo(player[2])
     end
     local wf_name = G_addWrapLb(self.bg,ccp(wf_photoSp:getPositionX(),wf_photoSp:getPositionY()-headW/2-16),name,G_getLS(20,16),200,{anchorCcp=ccp(0.5,1), lbType="center"})
     local wf_sc = G_addSp(self.bg,ccp(wf_photoSp:getPositionX()-headW/2-10,G_getPy(wf_name) - 50),"ac_lhlj_b_arena_score_icon.png",{anchorCcp = ccp(0.5,0.5)})
     local wf_score = G_addLb(wf_sc,ccp(G_getW(wf_sc) + 10,G_getH(wf_sc) / 2),beforeScore,G_getLS(18,18),{anchorCcp = ccp(0,0.5)})
     local diffScoreLb = G_addLb(wf_sc,ccp(G_getPx(wf_score)+G_getW(wf_score),G_getPy(wf_score)),"",G_getLS(18,18),{anchorCcp = ccp(0,0.5)})

     if diffScore > 0 then
        diffScoreLb:setColor(G_ColorGreen)
        diffScoreLb:setString(string.format("(+%d)", diffScore))
    else
        diffScoreLb:setColor(G_ColorRed)
        diffScoreLb:setString(string.format("(%d)", diffScore))
    end
end

function lhljBoxBattleArenaResult:showRewardList()
    local itemW1 = 95
    local midW1 = 48
    local num  = SizeOfTable(self.reward[1])
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,self.dialogWidth / 2,num)
    local cfg = {lhlj={{p2=1,index=1},{p2=1,index=2},{p2=1,index=3},{p2=1,index=4}}}
    for k,v in pairs(self.reward[1]) do
        G_addItem(self.bg,self.layerNum,ccp(posXTb[k],110),itemW1,v,{islhlj=true,anchorCcp = ccp(0.5,0.5)})
    end
end

function lhljBoxBattleArenaResult:eventHandler1(handler,fn,idx,cel)
    local mH = 125
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.reward) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(514,mH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local mw,mid = 95,48
        local cellData = self.reward[idx + 1]
        if cellData then
            -- local cfg = {lhlj={{p2=1,index=1},{p2=1,index=2},{p2=1,index=3},{p2=1,index=4}}}
            -- local rd = FormatItem(cfg,nil,true)
            for k,v in pairs(cellData) do
                local x = (k - 1) * (mw + mid)
                local ct_cost = G_addItem(cell,self.layerNum,ccp(x,mH),mw,v,{islhlj=true,anchorCcp = ccp(0,1)})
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

function lhljBoxBattleArenaResult:initFailView()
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


function lhljBoxBattleArenaResult:eventHandler2(handler,fn,idx,cel)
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

function lhljBoxBattleArenaResult:dispose()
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




