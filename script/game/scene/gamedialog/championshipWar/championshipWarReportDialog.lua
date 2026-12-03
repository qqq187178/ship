championshipWarReportDialog = commonDialog:new()

function championshipWarReportDialog:new(reportList,layerNum)
    local nc = {
        reportList = reportList,
        layerNum = layerNum,
        cellHeight = 120,
        cellNum = 0,
    }
    setmetatable(nc, self)
    self.__index = self
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/nbSkill.plist")--信息条背景（nbSkillBorder1.png）
    return nc
end

function championshipWarReportDialog:initData()
    local selfUid = playerVoApi:getUid()
    table.sort(self.reportList, function(a, b) if a.id < b.id then return true end end)    
    self.cellNum = SizeOfTable(self.reportList)
end

function championshipWarReportDialog:initTableView()
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, G_VisibleSizeHeight - 120))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 30))
    
    self:initData()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 40, G_VisibleSizeHeight - 135), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(20, 35))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function championshipWarReportDialog:eventHandler(handler, fn, index, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local cellW, cellH = G_VisibleSizeWidth - 40, self.cellHeight
        
        local report = self.reportList[index + 1]
        
        local function onCellClick()
            -- local function readCallBack(content)
            --     championshipWarVoApi:showReportDetailDialog(self.layerNum + 1,content)
            -- end
            -- championshipWarVoApi:readReport(report, readCallBack)
        end
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("nbSkillBorder1.png",CCRect(79, 43, 1, 1), onCellClick)
        backSprie:setContentSize(CCSizeMake(cellW, cellH - 10))
        -- backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        backSprie:setPosition(cellW / 2, cellH / 2)
        cell:addChild(backSprie)

        local iconBg = CCSprite:createWithSpriteFrameName("newLetterIconRead.png")
        iconBg:setAnchorPoint(ccp(0, 0.5))
        iconBg:setPosition(10, backSprie:getContentSize().height / 2)
        backSprie:addChild(iconBg)
        
        local selfUid = playerVoApi:getUid()
        local isVictory, enemyName = false, ""
        if tonumber(report.defuid) == tonumber(selfUid) then
            if report.win == 0 then
                isVictory = true
            end
            enemyName = report.attname
        elseif tonumber(selfUid) == tonumber(report.attuid) then
            if report.win == 1 then
                isVictory = true
            end
            enemyName = report.defname
        end
        local titleStr
        if isVictory then
            titleStr = getlocal("championshipWar_reportListTitle1", {enemyName})
        else
            titleStr = getlocal("championshipWar_reportListTitle2", {enemyName})
        end
        local titleLbWidth = backSprie:getContentSize().width - iconBg:getContentSize().width - iconBg:getPositionX() - 210
        local titleLb = GetTTFLabelWrap(titleStr, 24, CCSizeMake(titleLbWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter, "Helvetica-bold")
        titleLb:setAnchorPoint(ccp(0, 0.5))
        titleLb:setPosition(iconBg:getPositionX() + iconBg:getContentSize().width + 5, backSprie:getContentSize().height * 0.3)
        if isVictory then
            titleLb:setColor(G_ColorWhite)
        else
            titleLb:setColor(G_ColorRed)
        end
        backSprie:addChild(titleLb)

        local timeLb = GetTTFLabel(getlocal("serverwar_battle_num", {index + 1}), G_t4)
        timeLb:setAnchorPoint(ccp(0, 0.5))
        timeLb:setPosition(titleLb:getPositionX(), backSprie:getContentSize().height * 0.7)
        backSprie:addChild(timeLb)
        local function readCallBack(content,tag)
            if tag==11 then
                --如果没有战斗
                if content.report==nil or SizeOfTable(content.report)==0 then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
                else
                    local isAttacker=false
                    if content.type==1 then
                        isAttacker=true
                    end
                    local data={data=content,isAttacker=isAttacker,isReport=true}
                    data.battleType=self.battleType
                    battleScene:initData(data)
                end          
            elseif tag==16 then
                --检测是否被禁言
                if chatVoApi:canChat(self.layerNum)==false then
                    do return end
                end
                
                local playerLv=playerVoApi:getPlayerLevel()
                local timeInterval=playerCfg.chatLimitCfg[playerLv] or 0
                local diffTime=0
                if base.lastSendTime then
                    diffTime=base.serverTime-base.lastSendTime
                end
                if diffTime>=timeInterval then
                    self.canSand=true
                end
                if self.canSand==nil or self.canSand==false then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("time_limit_prompt",{timeInterval-diffTime}),true,self.layerNum+1)
                    do return end
                end
                self.canSand=false
                
                local sender=playerVoApi:getUid()
                local chatContent = getlocal("championshipWar_title") .. championshipWarVoApi:getRoundTitle(content.round) .. " " .. content.myInfo.name .. " VS " .. content.enemyInfo.name
                -- if content.type==1 then
                --     if content.isVictory==1 then
                --         chatContent=getlocal("arena_report_chat_msg",{content.enemyInfo.name})
                --     else
                --         chatContent=getlocal("arena_report_chat_msg1",{content.enemyInfo.name})
                --     end
                -- else
                --     if content.isVictory==1 then
                --         chatContent=getlocal("arena_report_chat_msg2",{content.enemyInfo.name})
                --     else
                --         chatContent=getlocal("arena_report_chat_msg3",{content.enemyInfo.name})
                --     end
                -- end
                -- if chatContent==nil then
                --     chatContent=""
                -- end
                --如果有联盟，选择联盟还是世界；没有则世界发送到世界 1为世界
                if content.report~=nil and SizeOfTable(content.report)>0 then
                    local hasAlliance=allianceVoApi:isHasAlliance()
                    local reportData=content.report or {}

                    local isAttacker
                    if content.type==1 then
                        isAttacker=true
                    else
                        isAttacker=false
                    end
                    if hasAlliance==false then
                        base.lastSendTime=base.serverTime
                        local senderName=playerVoApi:getPlayerName()
                        local params=playerVoApi:getPlayerDataForChatMsg(1,2,chatContent)
                        params["report"]=reportData
                        params["isExpedition"]=true
                        params["isAttacker"]=isAttacker
                        --chatVoApi:addChat(1,sender,senderName,0,"",params)
                        chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                        --mainUI:setLastChat()
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                    else
                        local function sendReportHandle(tag,object)
                            base.lastSendTime=base.serverTime
                            local channelType=tag or 1
                            
                            local senderName=playerVoApi:getPlayerName()
                            local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,chatContent)
                            params["report"]=reportData
                            params["isExpedition"]=true
                            params["isAttacker"]=isAttacker
                            local aid=playerVoApi:getPlayerAid()
                            if channelType==1 then
                                chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                            elseif aid then
                                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("read_email_report_share_sucess"),28)
                            end
                        end
                        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                        allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
                    end
                end
            end
        end

        local function onClickHandler(tag, obj)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            championshipWarVoApi:readReport(report,tag,readCallBack)
        end
        local playBtn = GetButtonItem("champ_playBtn.png", "champ_playBtn_down.png", "champ_playBtn_down.png", onClickHandler, 11)
        local shareBtn = GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png", onClickHandler, 16)
        local menuArr = CCArray:create()
        menuArr:addObject(playBtn)
        menuArr:addObject(shareBtn)
        local btnMenu = CCMenu:createWithArray(menuArr)
        btnMenu:setTouchPriority( - (self.layerNum - 1) * 20 - 2)
        btnMenu:setPosition(ccp(backSprie:getContentSize().width - 150, backSprie:getContentSize().height / 2))
        backSprie:addChild(btnMenu)

        playBtn:setPosition(0,0)
        shareBtn:setPosition(90,0)
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function championshipWarReportDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/nbSkill.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/nbSkill.pvr.ccz")
    self.reportList = nil
    self.cellHeight = nil
    self.cellNum = nil
    self = nil
end
