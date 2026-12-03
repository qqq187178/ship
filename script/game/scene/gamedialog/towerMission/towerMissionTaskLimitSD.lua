-- 潜艇巡逻 显示任务限制
towerMissionTaskLimitSD=smallDialog:new()
function towerMissionTaskLimitSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- G_ap("boatImage/newUI2/newUI_guideFlicker")
    return nc
end

function towerMissionTaskLimitSD:init(layerNum,parent,tid)

    self.layerNum = layerNum
    self.parent = parent

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local dialogBg = LuaCCSprite:createWithSpriteFrameName("towerMission_taskBg.png",function()end)
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    dialogBg:setAnchorPoint(ccp(0.5,0.5))
    dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(dialogBg,1)
    self.bgLayer=dialogBg

    local girlSp = G_addSp(dialogBg, ccp(-10,0), "guide3_hero_man1_new.png")

    local titleLb = GetTTFLabelWrap(getlocal("newhero_skill_unlock_need_title"),G_t4,CCSizeMake(375,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
    titleLb:setAnchorPoint(ccp(0, 0.5))
    titleLb:setPosition(210, dialogBg:getContentSize().height - 22)
    dialogBg:addChild(titleLb)

    local function goToHandler(p1, p2, tag)
        print(tag)
        local taskIdx = tag - 100
        local taskCfg = towerMissionVoApi:getTaskCfg(tid,taskIdx)
        self:close()
        G_closeAllCommonDialog()
        chapterTaskVoApi:gotoModelByType2(taskCfg)
    end

    local taskCfg = towerMissionVoApi:getTaskCfg(tid)

    for idx, cfg in pairs(taskCfg) do
        local cellBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("towerMission_black.png",CCRect(24,24,2,2),goToHandler)
        cellBgSp:setContentSize(CCSizeMake(405,70))
        cellBgSp:setAnchorPoint(ccp(0,1))
        cellBgSp:setPosition(titleLb:getPositionX(),dialogBg:getContentSize().height - 65 - (idx - 1) * (cellBgSp:getContentSize().height + 3))
        cellBgSp:setTouchPriority(-(self.layerNum-1)*20-3)
        cellBgSp:setTag(100 + idx)
        dialogBg:addChild(cellBgSp)

        local taskStr, curNum, taskNum = towerMissionVoApi:getTaskNameStr(tid, idx)
        taskStr = taskStr .. getlocal("super_weapon_challenge_troops_schedule",{FormatNumber(curNum),FormatNumber(taskNum)})
        local descLb = GetTTFLabelWrap(taskStr,G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0, 0.5))
        descLb:setPosition(10, cellBgSp:getContentSize().height / 2)
        cellBgSp:addChild(descLb)

        local flagPic = "newUI_gou.png"
        if curNum < taskNum then
            descLb:setColor(G_PropertyColor22)
            flagPic = "newUI_deldel.png"
        else
            descLb:setColor(G_PropertyColor18)
        end

        local gotoSp = G_addSp(cellBgSp, ccp(cellBgSp:getContentSize().width-10,cellBgSp:getContentSize().height/2), "newUI_goto.png", {anchorCcp=ccp(1,0.5)})
        G_addSp(cellBgSp, ccp(gotoSp:getPositionX()-gotoSp:getContentSize().width-10,gotoSp:getPositionY()), flagPic, {anchorCcp=ccp(1,0.5)})
    end

    -- 退出
    local function sureFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    -- local gotoItem=GetButtonItem6("newUI_btn2.png",sureFun,getlocal("confirm"),G_getLS(20,16))
    -- gotoItem:setAnchorPoint(ccp(0.5,0.5))
    -- gotoItem:setPosition(G_SW*0.7,45)

    -- local gotoMenu=CCMenu:createWithItem(gotoItem)
    -- gotoMenu:setPosition(0,0)
    -- gotoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    -- dialogBg:addChild(gotoMenu)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(1, 1, 1, 1),sureFun)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self:show()

end

function towerMissionTaskLimitSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
    end
    self.bgLayer = nil
    self = nil
    -- G_rp("boatImage/newUI2/newUI_guideFlicker")
end




