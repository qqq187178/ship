-- 海域争霸战线选择界面
serverSeaWarTeamFightLineSelectPanel=newSmallDialog:new()

function serverSeaWarTeamFightLineSelectPanel:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function serverSeaWarTeamFightLineSelectPanel:initContent()


    local bgWidth, bgHeight = self.conW,self.conH

    local jpgSp = G_addSp_noPlist(self.contentBg, "public/serverSeaWarTeam/sswt_selectRoadBkg.jpg", ccp(bgWidth/2,bgHeight-5), {anchorCcp=ccp(0.5,1), childNum=0})

    local posTb={ccp(160,bgHeight-100), ccp(215,bgHeight-275), ccp(400,bgHeight-320), ccp(380,bgHeight-115)}

    local curRoad = serverSeaWarTeamVoApi:getCurSelectRoad()
    local roadArrowTb = {}
    local function clickBuildHandler(object,param,tag)
        print("点击建筑 ：",tag)
        local idx = tag - 4
        if idx < 4 and idx ~= curRoad then
            if roadArrowTb[curRoad] then
                roadArrowTb[curRoad]:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_select_arrow0.png"))
            end
            curRoad = idx
            roadArrowTb[curRoad]:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("seaWar_select_arrow1.png"))
        end
    end

    for i=1,4 do
        local info={}
        info.pos=posTb[i]
        local curNum,totalNum=serverSeaWarTeamVoApi:getRoadMemberNum(i)
        info.numStr = i < 4 and getlocal("ac_redbagback_lb3",{curNum,totalNum}) or ""
        info.index=i+4
        local buildSp = serverSeaWarTeamVoApi:addBuiding(self.contentBg, info, clickBuildHandler, self.layerNum)
        local arrowPicIdx = 0
        if curRoad == i then
            arrowPicIdx = 1
        end
        if i < 4 then
            local arrowSp = G_addSp(buildSp, ccp(buildSp:getContentSize().width/2, buildSp:getContentSize().height), "seaWar_select_arrow"..arrowPicIdx..".png", {tag=101,childNum=1,anchorCcp=ccp(0.5, 0)})
            local move1 = CCMoveTo:create(0.3, ccp(G_getPx(arrowSp),G_getPy(arrowSp)+5))
            local move2 = CCMoveTo:create(0.3, ccp(G_getPx(arrowSp),G_getPy(arrowSp)))
            local seq = G_getActionSequence({move1,move2})
            arrowSp:runAction(CCRepeatForever:create(seq))
            table.insert(roadArrowTb, arrowSp)
        end
    end

    G_addScale9Sp(self.contentBg, ccp(bgWidth/2,0), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(jpgSp:getContentSize().width, 120), {anchorCcp=ccp(0.5,0), childNum=0, opacity=180} )

    local needTime = serverSeaWarTeamVoApi:getSelectRoadLeftTime()
    if needTime > 0 then
        self.selectLeftTime = G_addWrapLb(self.contentBg, ccp(5, 135), getlocal("serverSeaWarTeam_roadTimeDesc",{GetTimeStrForFleetSlot(needTime)}), G_getLS(20,16), self.conW-10, {fColor=G_ColorRed,childNum=1,anchorCcp=ccp(0,0.5), lbType="center"})
    end

    G_addWrapLb(self.contentBg, ccp(5, 85), getlocal("serverSeaWarTeam_main_fightLineSelectDesc"), G_getLS(20,16), self.conW-10, {childNum=1,anchorCcp=ccp(0,0.5), lbType="center"})
    
    local function sureFun()
        if curRoad == 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_roadNullPrompt"),28)
            do return end
        end
        if curRoad == serverSeaWarTeamVoApi:getCurSelectRoad() then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_roadSelectPrompt"),28)
            do return end
        end
        if serverSeaWarTeamVoApi:getSelectRoadLeftTime() > 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverSeaWarTeam_roadTimeDesc",{GetTimeStrForFleetSlot(needTime)}),28)
            do return end
        end
        local function confirm()
            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    eventDispatcher:dispatchEvent("sswt.main.refresh",{oType="roadFlag"})
                    self:close()
                end
            end
            socketHelper:serverSeaWarSetLine(requestCallBack,curRoad)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("serverSeaWarTeam_roadPrompt1"),nil,self.layerNum+1)
    end
    local rankBtn=G_addSp(self.contentBg, ccp(self.conW*0.5, 10), "newUI_btn5.png", {childNum=1,anchorCcp=ccp(0.5, 0), layerNum=self.layerNum, callFun=sureFun})
    G_addLb(rankBtn, G_getC(rankBtn), getlocal("dailyAnswer_tab1_btn"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})
end

function serverSeaWarTeamFightLineSelectPanel:tick()
    if self.selectLeftTime then
        local needTime = serverSeaWarTeamVoApi:getSelectRoadLeftTime()
        if needTime > 0 then
            self.selectLeftTime:setString(getlocal("serverSeaWarTeam_roadTimeDesc",{GetTimeStrForFleetSlot(needTime)}))
        else
            self.selectLeftTime:removeFromParentAndCleanup(true)
            self.selectLeftTime = nil
        end
    end
end

