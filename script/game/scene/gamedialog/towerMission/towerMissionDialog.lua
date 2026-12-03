
-- 爬塔关卡章节界面
towerMissionDialog=commonDialog:new()

function towerMissionDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.chapterBtnItem = nil

    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/towerMission/towerMissionImage")
    G_ap("public/acZzjx/acZzjx")
    return nc
end

function towerMissionDialog:initTableView()
    if newGuidMgr:isNewGuiding() == true then --新手引导结束 后续衔接弱引导
        newGuidMgr:toNextStep()
        chapterTaskVoApi:setCurIdx("towerMissionDialog")
        chapterTaskGuide:toNextStep({index=1},bid,1,curIdx)
    end

    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self:initContent()
end

function towerMissionDialog:initContent()
    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local topJpgSp=CCSprite:create("public/towerMission/towerMission_chapterMap.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topJpgSp:setAnchorPoint(ccp(0.5, 1))
    topJpgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 100)
    self.contentBg:addChild(topJpgSp)

    local topPromptLb = GetTTFLabelWrap(getlocal("towerMission_selectArea"), G_t4, CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    topPromptLb:setAnchorPoint(ccp(0.5, 1))
    topPromptLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - G_getLS(90, 80))
    self.contentBg:addChild(topPromptLb)

    local chapter={
        {pos={478, 99}}, -- 第一章
        {pos={223, 291}},
        {pos={75, 385}},
        {pos={261, 453}},
        {pos={442, 402}},
    }

    -- 当前选中的章节id
    self.chapterId = towerMissionVoApi:getMaxUnlockChapterId()

    local function clickChapterHandler(p1, p2, tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local chapterId = tag - 100
        if towerMissionVoApi:getChapterStatus(chapterId) == 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("towerMission_chapterPrompt",{towerMissionVoApi:getChapterName(chapterId-1)}),28)
            do return end
        end
        local sp = tolua.cast(self.contentBg:getChildByTag(tag), "LuaCCSprite")
        if sp then
            if self.chapterId == chapterId then -- 已选择，直接进入该章节
                towerMissionVoApi:showStageDialog(self.layerNum + 1, chapterId, self)
            else
                self:refreshChapterIconFrame(self.chapterId, 1)
                self.chapterId = chapterId
                self:refreshChapterIconFrame(self.chapterId)
                self:refreshBottomContent()
            end
        end
    end

    for k, v in pairs(chapter) do
        local chapterIcon = LuaCCSprite:createWithSpriteFrameName("towerMission_chapterStatus"..self:getChapterIconStatus(k)..".png", clickChapterHandler)
        chapterIcon:setPosition(v.pos[1], topJpgSp:getPositionY() + 40 - v.pos[2])
        chapterIcon:setTag(100 + k)
        chapterIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        self.contentBg:addChild(chapterIcon)

        local nameLb = GetTTFLabelWrap(towerMissionVoApi:getChapterName(k),G_getLS(24,20),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom,"Helvetica-Bold")
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(chapterIcon:getContentSize().width/2,chapterIcon:getContentSize().height - G_getLS(5, 10))
        chapterIcon:addChild(nameLb)
    end

    local bottomTitleBgSp = G_addSp(self.contentBg, ccp(G_SW*0.5, topJpgSp:getPositionY()-topJpgSp:getContentSize().height), "new_build_bkg4.png", {anchorCcp=ccp(0.5,1)})

    self.bottomTitleLb = GetTTFLabelWrap("",G_t5,CCSizeMake(bottomTitleBgSp:getContentSize().width - 100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bottomTitleLb:setAnchorPoint(ccp(0.5,0.5))
    self.bottomTitleLb:setPosition(getCenterPoint(bottomTitleBgSp))
    bottomTitleBgSp:addChild(self.bottomTitleLb)

    self.stageOkNumLb, self.okScheduleBar = towerMissionVoApi:addChapterScheduleContent(self.contentBg, self, self.layerNum, bottomTitleBgSp:getPositionX(), bottomTitleBgSp:getPositionY() - bottomTitleBgSp:getContentSize().height - 20, G_is5x(100, 50))
    self.okScheduleBar:setPercentage(towerMissionVoApi:getChapterStageOkNum(self.chapterId)/towerMissionVoApi:getMaxStageNum()*100)

    G_addSp(self.contentBg, ccp(G_SW*0.5, 0), "ac_zzjx_contentBg_v1.jpg", {anchorCcp=ccp(0.5, 0)})

    local function gotoHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        towerMissionVoApi:showStageDialog(self.layerNum+1, self.chapterId,self)
    end

    local gotoItem=GetButtonItem6("newUI_btn2.png",gotoHandler,getlocal("towerMission_gotoChapter"),G_getLS(20,16))
    gotoItem:setAnchorPoint(ccp(0.5,0.5))
    gotoItem:setPosition(self.okScheduleBar:getPositionX(),self.okScheduleBar:getPositionY()-self.okScheduleBar:getContentSize().height/2-G_getLS(100,50)-gotoItem:getContentSize().height/2)

    local gotoMenu=CCMenu:createWithItem(gotoItem)
    gotoMenu:setPosition(0,0)
    gotoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(gotoMenu,4)
end

function towerMissionDialog:refreshChapterIconFrame(chapterId, targetStatus)
    local sp = tolua.cast(self.contentBg:getChildByTag(chapterId + 100), "LuaCCSprite")
    if sp then
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("towerMission_chapterStatus"..(targetStatus or self:getChapterIconStatus(chapterId))..".png")
        sp:setDisplayFrame(frame)
    end
end

function towerMissionDialog:refreshChapterDisplayStatus(chapterId)
    self.chapterId = towerMissionVoApi:getMaxUnlockChapterId()
    self:refreshChapterIconFrame(chapterId)
    if self.chapterId == chapterId then
        self:refreshBottomContent()
    end
end

function towerMissionDialog:getChapterIconStatus(chapterId)
    local status = towerMissionVoApi:getChapterStatus(chapterId)
    if status and status > 0 and self.chapterId == chapterId then
        return 2
    else
        return status
    end
end

function towerMissionDialog:refreshBottomContent()
    if self.bottomTitleLb then
        self.bottomTitleLb:setString(getlocal("towerMission_chapterName"..self.chapterId))
    end
    self.stageOkNumLb:setString(getlocal("towerMission_stageOkNum",{towerMissionVoApi:getChapterStageOkNum(self.chapterId)}))
    self.okScheduleBar:setPercentage(towerMissionVoApi:getChapterStageOkNum(self.chapterId)/towerMissionVoApi:getMaxStageNum()*100)
    for k = 1, 2 do
        local sp = tolua.cast(self.contentBg:getChildByTag(k + 1000), "LuaCCSprite")
        if sp then
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("towerMission_box"..k.."_"..towerMissionVoApi:getChapterRewardBoxStatus(self.chapterId,k)..".png")
            sp:setDisplayFrame(frame)
        end
    end
end

function towerMissionDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/towerMission/towerMissionImage")
    G_rp("public/acZzjx/acZzjx")

end
