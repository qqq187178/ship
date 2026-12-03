-- 海域争霸 选择团员
serverSeaWarTeamSelectDefenderDialog=newSmallDialog:new()

function serverSeaWarTeamSelectDefenderDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.buildKey = nil
    nc.memberList = nil

    return nc
end

function serverSeaWarTeamSelectDefenderDialog:disposeOther()

end

function serverSeaWarTeamSelectDefenderDialog:initOtherParams(params)
    if params then
        if params.buildKey then
            self.buildKey = params.buildKey
        end
        if params.memberList then
            self.memberList = G_clone(params.memberList)
        end
    end
end

function serverSeaWarTeamSelectDefenderDialog:formatMemberList()
    local tmp = {}
    for k,v in pairs(self.memberList) do
        if v[7] == self.buildKey then
            table.insert(tmp, v)
            table.remove(self.memberList, k)
            do break end
        end
    end
    local function sortAsc(a, b)
        if (a[7] == "" and b[7] == "") or (a[7] ~="" and b[7] ~= "") then
            return tonumber(a[3]) > tonumber(b[3])
        elseif a[7] == "" and b[7] ~= "" then
            return true
        end
        return false
    end
    table.sort(self.memberList,sortAsc)
    for k,v in pairs(self.memberList) do
        table.insert(tmp, v)
    end
    self.memberList = tmp
end

-- 初始化内容，继承之后重写这个方法就行
function serverSeaWarTeamSelectDefenderDialog:initContent()

    print("buildKey == ",self.buildKey)
    G_dayin(self.memberList)

    local bgWidth = self.conW
    local bgHeight = self.conH

    local cellWidth = bgWidth
    local cellHeight = 106
    self:formatMemberList()
    local cellNum = #self.memberList
    
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellData = self.memberList[idx + 1]

            local function clickHandler()
                if self.listTv and self.listTv:getScrollEnable() == true and self.listTv:getIsScrolled() == false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    self:clickMember(cellData)
                end
            end
            
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9, 9, 2, 2),clickHandler)
            backSprie:setContentSize(CCSizeMake(cellWidth-15, cellHeight-6))
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:setPosition(cellWidth/2,cellHeight/2)
            cell:addChild(backSprie)

            local params = {}
            params.headWidth = 80
            params.posX = 20
            params.posY = G_getH(backSprie)-10
            params.parent = backSprie
            params.pic = cellData[4]
            params.border = cellData[8] or ""
            params.add = cellData[9] or ""
            G_addPhotoCommon(params)

            local userNameLb = G_addWrapLb(backSprie, ccp(params.posX*2+params.headWidth,params.posY), cellData[2], G_getLS(20,16), 200, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
            local userLvLb = G_addWrapLb(backSprie, ccp(params.posX*2+params.headWidth,params.posY-params.headWidth/2), G_LV()..cellData[5], G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
            local userFightLv = G_addWrapLb(backSprie, ccp(params.posX*2+params.headWidth,params.posY-params.headWidth), getlocal("platWar_power",{FormatNumber(tonumber(cellData[3]))}), G_getLS(20,16), 200, {anchorCcp=ccp(0,0), childNum=3, lbType="left", lbTypeV="bottom"})

            local buildSp, nameStr = nil, ""
            if cellData[7] == "" then -- 空闲
                buildSp = CCSprite:createWithSpriteFrameName("seaWar_mapBuild7.png")
                nameStr = getlocal("heroMiniSter_lb24")
                buildSp:setScale(80/G_getH(buildSp))
            else
                buildSp = serverSeaWarTeamVoApi:getBuildSp(cellData[7])
                if cellData[7] == self.buildKey then
                    nameStr = getlocal("serverSeaWarTeam_curBuild")
                else
                    nameStr = serverSeaWarTeamVoApi:getBuildName(cellData[7])
                end
                local buildCfg = serverSeaWarTeamVoApi:getBuildCfg(cellData[7])
                if buildCfg.bType == 1 then
                    buildSp:setScale(0.27)
                elseif buildCfg.bType == 2 then
                    buildSp:setScale(0.4)
                elseif buildCfg.bType == 3 then
                    buildSp:setScale(0.33)
                end
            end
            buildSp:setPosition(G_getW(backSprie)-85,G_getH(backSprie)/2)
            backSprie:addChild(buildSp)

            local nameBgSp = G_addSp(backSprie, ccp(G_getPx(buildSp),8), "seaWar_main_lbBkg.png", {anchorCcp=ccp(0.5,0), noTouch=true, childNum=3})
            G_addWrapLb(nameBgSp, getCenterPoint(nameBgSp), nameStr, G_getLS(18,16), 150, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    local tvHeight = self.conH - 10
    self.listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,tvHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setAnchorPoint(ccp(0,0))
    self.listTv:setPosition(ccp(0,5))
    self.listTv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.listTv)
        
    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.contentBg:getPositionY()-5, self.contentBg:getPositionY()-5-tvHeight}, 5}
end

function serverSeaWarTeamSelectDefenderDialog:clickMember(userData)
    local status = 3
    if G_checkIsSameString(userData[7], self.buildKey) == true then
        status = 1
    else
        if userData[7] ~= "" then
            status = 2
        end
    end
    local function confirm()
        local function requestCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:close()
            if self.closeCallBack then
                self.closeCallBack()
            end
        end
        serverSeaWarTeamVoApi:requestSetDefender(requestCallBack,self.buildKey,userData[1],status==1 and 0 or 1,userData[7])
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("serverSeaWarTeam_selectPrompt"..status),nil,self.layerNum+1)
end




