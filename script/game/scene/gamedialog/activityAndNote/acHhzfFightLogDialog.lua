
acHhzfFightLogDialog=commonDialog:new()

function acHhzfFightLogDialog:new(layerNum, dataTb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.dataTb = dataTb
    return nc
end

function acHhzfFightLogDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-180+80),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,5)
    
    G_setCache("ac_hhzf_fight_log_redTip", "0")
    -- local function deleteFun()
    -- end
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW*0.5, 50), nil, "letterBtnDelete_Down.png", "letterBtnDelete_Down.png", deleteFun, {childNum=9, anchorCcp=ccp(0.5,0.5)})    
end

function acHhzfFightLogDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.dataTb
    elseif fn=="tableCellSizeForIndex" then
        if self.dataTb[idx+1][8]==1 or self.dataTb[idx+1][8]==2 then
            return  CCSizeMake(G_SW, 300)
        else
            return  CCSizeMake(G_SW, 225)
        end
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cfg = acHhzfVoApi:getCfg()

        local v = self.dataTb[idx+1]
        local reportId = v[1]
        local attUid = v[2]
        local defUid = v[3]
        local attName = v[4]
        local defName = v[5]
        local isWin = tonumber(v[6])==1
        local info = v[7]
        local type = tonumber(v[8]) --1战斗报告 4采集返回 3拾取  1 打npc 有船的  2是打矿点有玩家助手的
        local attGetRes = tonumber(v[9])
        local timeStr = G_getDataTimeStr(tonumber(v[10] or 0))
        local troopsTb1=info.dmginfo and info.dmginfo[1]
        local troopsTb2=info.dmginfo and info.dmginfo[2]
        local loseRes = nil

        local ch = 225
        if type==1 or type==2 then
            ch = 300
        end

        local resultStr = ""
        local descStr = ""
        local pos = info.place or {1,1}
        if type==1 or type==2 then
            if type==1 then
                local npcType = tonumber(v[3])
                local npcLv = tonumber(v[5])
                defName = getlocal("ac_hhzf_map_islane_"..npcType)
                if npcType~=4 then
                    defName = defName.." "..G_LV()..npcLv
                end
            end
            -- 如果自己被打，战报反过来写
            if defUid==playerVoApi:getUid() then
                isWin=not isWin
                descStr = getlocal("ac_hhzf_fight_log_lb14", {defName, attName, pos[1], pos[2]})
                troopsTb1=info.dmginfo and info.dmginfo[2]
                troopsTb2=info.dmginfo and info.dmginfo[1]
                attGetRes=info.dapoint and info.dapoint or 0
                loseRes=tonumber(v[9]) or 0 --info.dpoint and info.dpoint or 0
            else
                descStr = getlocal("ac_hhzf_fight_log_lb6", {attName, defName, pos[1], pos[2]})
            end
            resultStr = isWin and getlocal("ac_hhzf_fight_log_lb1") or getlocal("ac_hhzf_fight_log_lb2")

            local function reportFun()
                local vo = acHhzfVoApi:getAcVo()
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData2(data)
                    if ret==true and sData.data then
                        battleScene:initData({data=sData.data, isReplay=true},self.layerNum+1)
                    end
                end
                socketHelper2:seawarserver_report(realSwitchSubTab, reportId)
            end
            G_addBtn(cell, self.layerNum, ccp(560, 60), nil, "ac_hhzf_fight_log_report.png", "ac_hhzf_fight_log_report.png", reportFun, {anchorCcp=ccp(0.5,0.5), childNum=3})    
        elseif type==4 then
            resultStr = getlocal("ac_hhzf_fight_log_lb3")
            local npcType = tonumber(v[3])
            local npcLv = tonumber(v[5])
            defName = getlocal("ac_hhzf_map_islane_"..npcType)
            descStr = getlocal("ac_hhzf_fight_log_lb7", {defName, npcLv, pos[1], pos[2]})
        elseif type==3 then
            resultStr = attGetRes>0 and getlocal("ac_hhzf_fight_log_lb4") or getlocal("ac_hhzf_fight_log_lb5")
            descStr = attGetRes>0 and getlocal("ac_hhzf_fight_log_lb8") or getlocal("ac_hhzf_fight_log_lb9")
        end
        
        local iconW = 60
        local bw = 622
        local bh = ch-5
        local sy = bh-20
        local bkgStr = "ac_hhzf_fight_log_"..(isWin and "win" or "lose")..".png"
        local backBg = G_addScale9Sp(cell, ccp(G_SW*0.5, ch), bkgStr, CCRect(320, 200, 1, 1), CCSizeMake(bw, bh), {anchorCcp=ccp(0.5,1), childNum=1})
        local emailIcon = G_addSp(backBg, ccp(5, sy), "ac_hhzf_fight_log_icon1.png", {anchorCcp=ccp(0,0.5), childNum=1})
        local resultLb = G_addLb(backBg, ccp(50, sy), resultStr, 20, {anchorCcp=ccp(0, 0.5)})
        local timeLb = G_addLb(backBg, ccp(bw-5, sy), timeStr, 20, {anchorCcp=ccp(1, 0.5)})
        sy = sy - 35
        G_addWrapLb(backBg, ccp(10, sy), descStr, G_getLS(20,18), 600, {anchorCcp=ccp(0, 0.5),lbType="left"})

        -- 获得
        sy = sy - 45
        local winLb = G_addWrapLb(backBg, ccp(10, sy), getlocal("ac_hhzf_fight_log_lb10"), G_getLS(20,18), 80, {anchorCcp=ccp(0, 0.5),lbType="left"})
        local sx = G_getPx(winLb)+G_getW(winLb)+5
        if attGetRes>0 then
            local itemData = FormatItem(G_clone(cfg.rankProp))[1]
            itemData.num = attGetRes
            local icon,scale,numLabel = G_addItem(backBg, self.layerNum, ccp(sx, sy), 60, itemData, {anchorCcp=ccp(0,0.5),touchNum=3, childNum=2, isShowNum=true, isNoBg=true})
            numLabel:setPosition(G_getPx(numLabel)+iconW, G_getPy(numLabel)+iconW*0.3)
        else
            G_addLb(backBg, ccp(sx, sy), getlocal("ac_hhzf_fight_log_lb12"), 20, {anchorCcp=ccp(0, 0.5)})
        end
        -- 损失
        sy = sy - 73
        local isLose = false
        G_addWrapLb(backBg, ccp(10, sy), getlocal("ac_hhzf_fight_log_lb11"), G_getLS(20,18), 80, {anchorCcp=ccp(0, 0.5),lbType="left"})
        local sidx = 0
        if troopsTb1 then
            for k,v in pairs(troopsTb1) do
                local shipInfo=Split(v,"-")
                if shipInfo and SizeOfTable(shipInfo)>0 then
                    local shipId=tonumber(RemoveFirstChar(shipInfo[1]))
                    local loseNum=tonumber(shipInfo[3])
                    if loseNum and loseNum>0 then
                        isLose = true
                        local myIcon = tankVoApi:getFleetPicSp(shipId,nil,4)
                        myIcon:setAnchorPoint(ccp(0, 0))
                        myIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                        myIcon:setScale(iconW/myIcon:getContentSize().height)
                        myIcon:setPosition(sx+sidx*(iconW+5), sy-30)
                        backBg:addChild(myIcon, 2)

                        local lostBg = G_addScale9Sp(backBg, ccp(G_getPx(myIcon), G_getPy(myIcon)), "BlackBg.png",CCRect(3,3,1,1), CCSizeMake(iconW, 20), {anchorCcp=ccp(0,0), childNum=3, opacity=180})
                        G_addLb(lostBg, G_getC(lostBg), -1*loseNum, 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorRed})
                        sidx = sidx + 1
                    end
                end
            end
        end
        if loseRes and loseRes>0 then
            isLose=true
            local itemData = FormatItem(G_clone(cfg.rankProp))[1]
            itemData.num = loseRes
            local icon,scale,numLabel = G_addItem(backBg, self.layerNum, ccp(sx+sidx*(iconW+5), sy), 60, itemData, {anchorCcp=ccp(0,0.5),touchNum=3, childNum=2, isShowNum=true, isNoBg=true})
            numLabel:setPosition(G_getPx(numLabel)+iconW, G_getPy(numLabel)+iconW*0.3)
        end
        if isLose==false then
            G_addLb(backBg, ccp(sx, sy), getlocal("ac_hhzf_fight_log_lb12"), 20, {anchorCcp=ccp(0, 0.5)})
        end

        if type~=1 and type~=2 then
            return cell
        end

        -- 击败
        sy = sy - 20 - iconW
        local isLose = false
        G_addWrapLb(backBg, ccp(10, sy), getlocal("ac_hhzf_fight_log_lb13"), G_getLS(20,18), 80, {anchorCcp=ccp(0, 0.5),lbType="left"})
        if troopsTb2 then
            local sidx = 0
            for k,v in pairs(troopsTb2) do
                local shipInfo=Split(v,"-")
                local shipId=tonumber(RemoveFirstChar(shipInfo[1]))
                if shipId then
                    local loseNum=tonumber(shipInfo[3])
                    if loseNum>0 then
                        isLose = true
                        local myIcon = tankVoApi:getFleetPicSp(shipId,nil,4)
                        myIcon:setAnchorPoint(ccp(0, 0))
                        myIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                        myIcon:setScale(iconW/myIcon:getContentSize().height)
                        myIcon:setPosition(sx+sidx*(iconW+5), sy-30)
                        backBg:addChild(myIcon, 2)

                        local lostBg = G_addScale9Sp(backBg, ccp(G_getPx(myIcon), G_getPy(myIcon)), "BlackBg.png",CCRect(3,3,1,1), CCSizeMake(iconW, 20), {anchorCcp=ccp(0,0), childNum=3, opacity=180})
                        G_addLb(lostBg, G_getC(lostBg), -1*loseNum, 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorRed})
                        sidx = sidx + 1
                    end
                end
            end
        end
        if isLose==false then
            G_addLb(backBg, ccp(sx, sy), getlocal("ac_hhzf_fight_log_lb12"), 20, {anchorCcp=ccp(0, 0.5)})
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfFightLogDialog:updateUI()
end

function acHhzfFightLogDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




