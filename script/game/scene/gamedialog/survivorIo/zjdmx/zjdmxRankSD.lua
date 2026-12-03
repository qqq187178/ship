zjdmxRankSD=newSmallDialog:new()

function zjdmxRankSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self


	return nc
end

function zjdmxRankSD:disposeOther()
end

function zjdmxRankSD:initOtherParams(params)
    if params then
        if params.rlist then
            self.rlist = params.rlist
        end
    end
end

function zjdmxRankSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local function closePanel()
        self:close()
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 1, layerNum=self.layerNum, anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=3, callFun = closePanel})
    local mw,mh = 554,782
    local cfg = zjdmxVoApi:getCfg()
    local vo = zjdmxVoApi:getVo()
    local acVo = zjdmxVoApi:getVo()

    local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH*0.5), "zjdmx_panel_bkg2.png", CCRect(5,55, 1, 1), CCSizeMake(mw,mh), { anchorCcp = ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=function()end})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("mainRank"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local closeFunc = function()
        self:close()
    end
    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1), touchNum=5})

    -- time
    local timeBkg = G_addSp(bg,ccp(mw*0.5,mh-45),"zjdmx_rank_timeBkg.png",{anchorCcp = ccp(0.5,1)})
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt-3600*24)
    timeStr = getlocal("activity_timeLabel").." "..timeStr
    G_addWrapLb(bg,ccp(10, mh-60),timeStr,G_getLS(22,20),mw-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=ccc3(206,125,49)})

    local timeStr = activityVoApi:getActivityTimeStr(acVo.acEt-3600*24, acVo.acEt)
    timeStr = getlocal("recRewardTime").." "..timeStr
    G_addWrapLb(bg,ccp(10, mh-90),timeStr,G_getLS(22,20),mw-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=ccc3(206,125,49)})

    -- desc
    local x1,x2,x3 = 40,270,460
    local descBkg = G_addSp(bg,ccp(mw*0.5,mh-45-G_getH(timeBkg)-5),"zjdmx_rank_descBkg.png",{anchorCcp = ccp(0.5,1)})
    G_addLb(descBkg,ccp(x1, G_getH(descBkg)*0.5),getlocal("rank"),G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37,57,64)})
    G_addLb(descBkg,ccp(x2, G_getH(descBkg)*0.5),getlocal("playerName"),G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37,57,64)})
    G_addLb(descBkg,ccp(x3, G_getH(descBkg)*0.5),getlocal("city_info_power"),G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37,57,64)})

    local rankNum = getlocal("dimensionalWar_out_of_rank")
    local scoreNum = vo.fc
    local inRank = false
    for k,v in pairs(self.rlist) do
        if v and v[2] and v[2]==playerVoApi:getUid() then
            scoreNum = v[7]
            rankNum = k
            inRank = true
        end
    end
    local myBkg=G_addSp(bg,ccp(mw*0.5, 20),"zjdmx_rank_myBkg.png",{anchorCcp = ccp(0.5,0)})
    G_addLb(myBkg,ccp(30, G_getH(myBkg)*0.5+5),getlocal("activity_fightRank_fight_num", {scoreNum}),20, {anchorCcp=ccp(0,0), isBold=true, fColor=ccc3(147,73,0)})
    G_addLb(myBkg,ccp(30, G_getH(myBkg)*0.5-5),getlocal("ac_Hfdz_task_tab2_lb8", {rankNum}),20, {anchorCcp=ccp(0,1), isBold=true, fColor=ccc3(147,73,0)})
    G_addSp(myBkg,ccp(mw-36,G_getH(myBkg)*0.5),"zjdmx_rank_reward_btn.png",{callFun = function()
        zjdmxVoApi:showRankRewardSD(self.layerNum)
    end,layerNum = self.layerNum ,anchorCcp=ccp(1,0.5),  touchNum=5})

    if vo.rank==nil and inRank==true and base.serverTime>acVo.acEt-3600*24 and base.serverTime<acVo.acEt then
        local bmenu,btn,lb=G_addBtn(myBkg, self.layerNum, ccp(mw-90,G_getH(myBkg)*0.5), getlocal("activity_continueRecharge_reward"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", function()

                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data then
                        zjdmxVoApi:updateData(sData.data.zjdmx)
                        FormatItem2(sData.data.zjdmx.reward, true, true)
                        if btn then
                            btn:setPositionX(99999)
                        end
                    end
                end
                socketHelper:zjdmx_battle_rankreward(rankNum, callback)
        end, {anchorCcp=ccp(1, 0.5), scale=0.8, touchNum=5})
        lb:setColor(ccc3(37,57,64))
    end

    G_addWrapLb(bg,ccp(25, -30),getlocal("zjdmx_rank_desc", {cfg.rankLimit}),G_getLS(22,20),mw-50, {anchorCcp=ccp(0,1), lbType="center", isBold=true})

    local rankInfoList = self.rlist

    if #rankInfoList>0 then                                                                                                                                             
        local cellWidth = 520
        local cellHeight = 110
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return #rankInfoList
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local cellIdx = idx+1
                local cellData = rankInfoList[cellIdx]
                local backSprite=G_addSp(cell,ccp(0, cellHeight),"zjdmx_rank_cellBkg"..(cellIdx>3 and 4 or cellIdx)..".png",{anchorCcp = ccp(0,1)})
                local bgWidth = backSprite:getContentSize().width
                local bgHeight = backSprite:getContentSize().height

                local rankBg = CCSprite:createWithSpriteFrameName("zjdmx_rank_icon"..(cellIdx>3 and 4 or cellIdx)..".png")
                rankBg:setAnchorPoint(ccp(0.5, 0.5))
                rankBg:setPosition(x1, cellHeight*0.5)
                backSprite:addChild(rankBg)

                if cellIdx>3 then
                    G_addLb(rankBg,G_getC(rankBg),cellIdx,20, {anchorCcp=ccp(0.5,0.5), isBold=true})
                end

                local params = {}
                params.posX = 40+40
                params.posY = cellHeight*0.5+40
                params.headWidth = 80
                params.parent = backSprite
                params.pic = cellData[4] or playerVoApi:getPic()
                params.border = cellData[5]==nil and "" or cellData[5]
                params.add = cellData[6]==nil and "" or cellData[6]
                local photoBgSp = G_addPhotoCommon(params)

                G_addLb(backSprite,ccp(x2, G_getH(backSprite)*0.5),"S"..cellData[1].." "..cellData[3],20, {anchorCcp=ccp(0.5,0.5), isBold=true, fColor=ccc3(37,57,64)})
                G_addLb(backSprite,ccp(x3, G_getH(backSprite)*0.5),cellData[7],20, {anchorCcp=ccp(0.5,0.5), isBold=true, fColor=ccc3(147,73,0)})
                
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,G_getPy(descBkg)-G_getH(descBkg)-5-120),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(17, 120)
        listTv:setMaxDisToBottomOrTop(80)
        self.bg:addChild(listTv)
    else
        G_addWrapLb(bg,ccp(25, mh*0.5),getlocal("killRace_rank_no_player"),G_getLS(22,20),mw-50, {anchorCcp=ccp(0,0.5), lbType="center"})
    end
end

