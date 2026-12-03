-- 狭路相逢 部队操作小界面
narrowBattleTeamOperateSD=newSmallDialog:new()

function narrowBattleTeamOperateSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function narrowBattleTeamOperateSD:initOtherParams(params)
    if params.memberData then
        self.memberData = params.memberData
    end
end

function narrowBattleTeamOperateSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    local btnType1, btnType2 = 0, 0
    local curLineId = narrowBattleVoApi:getUserOfLine(self.memberData.uid)
    if curLineId == 1 then
        btnType1 = 2
        btnType2 = 3
    elseif curLineId == 2 then
        btnType1 = 1
        btnType2 = 3
    elseif curLineId == 3 then
        btnType1 = 1
        btnType2 = 2
    end
    
    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 13 then
            narrowBattleVoApi:showOtherTroopsSD(self.layerNum+1, self.memberData.uid)
            self:close()
        else
            if G_checkIsSameNumber(self.memberData.uid, playerVoApi:getUid()) == false and allianceVoApi:checkIsAllianceManager() == false then
                G_showTipsDialog(getlocal("bestMixer_allot_prompt"))
                do return end
            end
            local tarLineId = tag == 11 and btnType1 or btnType2 
            local function setCallBack()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                eventDispatcher:dispatchEvent("narrowBattle.teamInfoTab.refresh"..curLineId,{lineId=curLineId})
                eventDispatcher:dispatchEvent("narrowBattle.teamInfoTab.refresh"..tarLineId,{lineId=tarLineId})
                eventDispatcher:dispatchEvent("narrowBattle.lineInfo.refresh",{})
                self:close()
            end
            narrowBattleVoApi:requestSetLine(setCallBack,tarLineId,self.memberData.uid,true)
        end
    end

    G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2, self.conH), getlocal("narrowBattle_line"..btnType1), "newUI_btn4.png", "newUI_btn4.png", clickHandler, {tag=11, useBtn6=true, anchorCcp=ccp(0.5,1), touchNum=3})

    G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2, self.conH-80), getlocal("narrowBattle_line"..btnType2), "newUI_btn4.png", "newUI_btn4.png", clickHandler, {tag=12, useBtn6=true, anchorCcp=ccp(0.5,1), touchNum=3})

    G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2, self.conH-160), getlocal("narrowBattle_troopInfo"), "newUI_btn4.png", "newUI_btn4.png", clickHandler, {tag=13, useBtn6=true, anchorCcp=ccp(0.5,1), touchNum=3})


end




