--战术组件主面板第三个页签“芯片”
tacticalMainTab2={}

function tacticalMainTab2:new(wID)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.list = nil
    self.showIndex = nil
    self.bottomHeight = nil--底部高度

    self.showChipTitle = nil
    self.chipFragmentList = nil
    self.noFragmentLb = nil

    self.tv = nil
    --accessoryBling.png
    return nc
end

function tacticalMainTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.layerNum=layerNum
    self.parent=parent

    local mainBg=CCSprite:create("public/tactical/tactical_main_tab1_bg.jpg")
    mainBg:setAnchorPoint(ccp(0.5,1))
    mainBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80))
    self.bgLayer:addChild(mainBg)

    self.bottomHeight = mainBg:getPositionY() - 450

    self:initPageLayer()
    self:initTableView()
    return self.bgLayer
end

--用户处理特殊需求,没有可以不写此方法
function tacticalMainTab2:initPageLayer()
    self.list={}
    local len = 6
    for i=1,len do
        local layer=self:initTacticalDetail(i)
        self.list[i]=layer
        layer:setAnchorPoint(ccp(0.5,1))
        layer:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80))
        self.bgLayer:addChild(layer)
    end
    -- 检测边界
    local function checkBound(toType,isTouch)
      -- 往左(减)
      if toType==1 then
          -- 如果达到最大值，则无法左滑
          if self.showIndex > 1 then
              return true
          end 
      else -- 往右(加)
          if self.showIndex < len then -- 第一页为最新的，则无法往右
              return true
          end
      end
      return false
    end
    require "luascript/script/componet/pageDialog"
    self.tacticalLayer=pageDialog:new()
    local isShowBg=false
    local isShowPageBtn=true

    local function updateBtnByPage(selectPage)
        if self.tacticalLayer then
            local leftFlag,rightFlag
            if selectPage>=len then
                self.tacticalLayer:setBtnEnabled(2,false)
                self.tacticalLayer:setBtnEnabled(1,true)
                leftFlag = tacticalVoApi:hasTacticalChipCanUp(1,selectPage-1)
                self.tacticalLayer:setBtnIconShow(1,leftFlag)
            elseif selectPage<=1 then
                self.tacticalLayer:setBtnEnabled(1,false)
                self.tacticalLayer:setBtnEnabled(2,true)
                rightFlag = tacticalVoApi:hasTacticalChipCanUp(selectPage+1,len)
                self.tacticalLayer:setBtnIconShow(2,rightFlag)
            else
                self.tacticalLayer:setBtnEnabled(1,true)
                self.tacticalLayer:setBtnEnabled(2,true)
                leftFlag = tacticalVoApi:hasTacticalChipCanUp(1,selectPage-1)
                rightFlag = tacticalVoApi:hasTacticalChipCanUp(selectPage+1,len)
                self.tacticalLayer:setBtnIconShow(1,leftFlag)
                self.tacticalLayer:setBtnIconShow(2,rightFlag)
            end    
        end
    end

    local function onPage(topage)
        self.showIndex = topage
        self:refresh()
        updateBtnByPage(topage)
    end
    local layerSize = CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-self.bottomHeight)
    local posY= self.bottomHeight + layerSize.height/2 + 10
    local leftBtnPos=ccp(60,posY)
    local rightBtnPos=ccp(G_VisibleSizeWidth-60,posY)
    self.tacticalLayer:create("panelItemBg.png",layerSize,CCRect(20, 20, 10, 10),self.bgLayer,ccp(20,self.bottomHeight),self.layerNum,self.showIndex,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,checkBound,nil,nil,"acc_left_btn.png")
    if self.showIndex == nil then
        self.showIndex = 1
    end
    updateBtnByPage(self.showIndex)
end


function tacticalMainTab2:initTacticalDetail(tPos)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local contentLayer=CCSprite:create("public/tactical/tactical_main_tab2_bg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local contentWidth = contentLayer:getContentSize().width
    local contentHeight = contentLayer:getContentSize().height
    --setTag 1~3 芯片  11~13 芯片按钮 21~29 星星  30 图标 31等级
    local tIcon=tacticalVoApi:getTacticalIconByPos(tPos)
    tIcon:setAnchorPoint(ccp(0.5,0.5))
    tIcon:setPosition(ccp(contentWidth/2,contentHeight/2))
    contentLayer:addChild(tIcon)
    tIcon:setTag(30)

    local nameLb=GetTTFLabel(getlocal("tactical_pos",{tPos}),G_t10)
    nameLb:setAnchorPoint(ccp(0.5,0.5))
    nameLb:setPosition(ccp(contentWidth/2,contentHeight/2+85))
    contentLayer:addChild(nameLb)

    local tVo = tacticalVoApi:getTacticalVoByPos(tPos)
    local showLv = 0
    if tVo then
        showLv = tVo:getLevel()
    end

    self:updateStar(tPos,contentLayer)

    self:updateChip(tPos,contentLayer)


    local lvLb = GetTTFLabel(G_LV()..showLv,18)
    lvLb:setAnchorPoint(ccp(0,0.5))
    lvLb:setPosition(ccp(contentWidth/2+30,contentHeight/2 - 40))
    contentLayer:addChild(lvLb)
    lvLb:setTag(31)

    return contentLayer
end

function tacticalMainTab2:updateLv(tPos,contentLayer)
    local lvLb = tolua.cast(contentLayer:getChildByTag(31),"CCLabelTTF")
    local tVo = tacticalVoApi:getTacticalVoByPos(tPos)
    local showLv = 0
    if tVo then
        showLv = tVo:getLevel()
    end
    lvLb:setString(G_LV()..showLv)
end

function tacticalMainTab2:updateStar(tPos,contentLayer)
    --星级
    local starPic,starSp
    local iconSize = 24
    local maxNum = tacticalVoApi:getMaxStar()
    local tVo = tacticalVoApi:getTacticalVoByPos(tPos)
    local curStar = 0
    if tVo then
        curStar = tVo:getStar()
    end
    local posX,posY = (contentLayer:getContentSize().width - iconSize * maxNum)/2 + iconSize/2,contentLayer:getContentSize().height/2 + 130 - iconSize/2 - 4
    for s=1,maxNum do
        starSp = tolua.cast(contentLayer:getChildByTag(20+s),"CCSprite")
        if starSp then
            starSp:removeFromParentAndCleanup(true)
            starSp = nil
        end
        if curStar < s then
            starPic = "tactical_star2.png"
        else
            starPic = "tactical_star1.png"
        end
        starSp = CCSprite:createWithSpriteFrameName(starPic)
        starSp:setAnchorPoint(ccp(0.5,0.5))
        starSp:setPosition(ccp(posX,posY))
        starSp:setScale((iconSize-2)/starSp:getContentSize().width)
        contentLayer:addChild(starSp)
        starSp:setTag(20+s)
        posX = posX + iconSize
    end
end

--刷新芯片显示
function tacticalMainTab2:updateChip(tPos,contentLayer)
    --芯片
    local chipSp,doStr,doMenu,doItem
    local posX = contentLayer:getContentSize().width/2 - 180
    local posY 
    local function clickChip(tag)
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showChipDetailDialog(self.layerNum+1,tPos,tag)
    end

    local function doUpChip(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local chipid,status,unlockLv = tacticalVoApi:getChipByPosAndIndex(tPos,tag)
        if chipid and chipid ~= 0 then
            if status == -1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_chip_lockTip",{tPos,unlockLv}),30)
            else
                local chipCfg = tacticalVoApi:getChipCfgById(chipid)
                if chipCfg.nextId and tacticalVoApi:checkChipColorIsMax(chipid) == false then
                    local function callBackAutoGet()
                        self:update(tPos)
                        if self.parent then
                            self.parent:update(1)
                        end
                    end

                    local dLayerNum = self.layerNum+1
                    local function upCallBack()--激活或进阶后的回调
                        local costFragmentId,moreNum = tacticalVoApi:getAutoDecomposeData()
                        local autoGet = tacticalVoApi:getFragmentAutoGetReward(costFragmentId,tonumber(moreNum))
                        if autoGet then
                            tacticalVoApi:showAutoDecomposeDialog(dLayerNum,autoGet,callBackAutoGet)
                        else
                            callBackAutoGet()
                        end
                    end

                    local function upCallBack1()
                        local upFlag = 2--进阶
                        local newChipId,newStatus = tacticalVoApi:getChipByPosAndIndex(tPos,tag)
                        local chipCfg = tacticalVoApi:getChipCfgById(newChipId)
                        if chipCfg and chipCfg.color == 1 then
                            upFlag = 1
                        end
                        tacticalVoApi:showUpStarSuccess(nil,{newChipId,upFlag},self.layerNum+1,upCallBack)
                    end
                    tacticalVoApi:showChipUpDialog(self.layerNum+1,tPos,tag,upCallBack1)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("tactical_chipToMaxTip"),30)
                end
            end
        end
    end
    for j=1,3 do
        if j == 2 then
            posY = 90
        else
            posY = 150
        end
        chipSp = tolua.cast(contentLayer:getChildByTag(j),"CCSprite")
        if chipSp then
            chipSp:stopAllActions()
            chipSp:removeFromParentAndCleanup(true)
            chipSp = nil
        end
        doMenu = tolua.cast(contentLayer:getChildByTag(10+j),"CCMenu")
        if doMenu then
            doMenu:removeFromParentAndCleanup(true)
            doMenu = nil
        end
        local chipid,status = tacticalVoApi:getChipByPosAndIndex(tPos,j)
        local btnPicNormal,btnPicDown = "aD_btn.png","aD_btnDown.png"
        if chipid and chipid ~= 0 then
            if status == -1 then
                doStr = getlocal("tactical_do1")--1 激活 2 进化
            else
                if status == 1 then--已激活
                    doStr = getlocal("tactical_do2")
                    btnPicNormal,btnPicDown = "aD_small_btn.png","aD_small_btn_down.png"
                else
                    doStr = getlocal("tactical_do1")
                end
            end
            chipSp=tacticalVoApi:getChipIconById(chipid,status,clickChip,-(self.layerNum-1)*20-3)
            chipSp:setAnchorPoint(ccp(0.5,0.5))
            chipSp:setPosition(ccp(posX,posY))
            contentLayer:addChild(chipSp)
            chipSp:setTag(j)

            if status == 1 then
                local blingSp=CCSprite:createWithSpriteFrameName("accessoryBling.png")
                blingSp:setOpacity(0)
                blingSp:setPosition(chipSp:getContentSize().width/2,chipSp:getContentSize().height - blingSp:getContentSize().height/4 - 5)
                chipSp:addChild(blingSp)
                local fadeIn=CCFadeIn:create(0.6)
                local moveTo1=CCMoveTo:create(0.6,ccp(chipSp:getContentSize().width/2,chipSp:getContentSize().height/2 - 5))
                local fadeInArr=CCArray:create()
                fadeInArr:addObject(fadeIn)
                fadeInArr:addObject(moveTo1)
                local fadeInSpawn=CCSpawn:create(fadeInArr)
                local fadeOut=CCFadeOut:create(0.6)
                local moveTo2=CCMoveTo:create(0.6,ccp(chipSp:getContentSize().width/2,blingSp:getContentSize().height/4 - 5))
                local fadeOutArr=CCArray:create()
                fadeOutArr:addObject(fadeOut)
                fadeOutArr:addObject(moveTo2)
                local fadeOutSpawn=CCSpawn:create(fadeOutArr)
                local delay=CCDelayTime:create(0.8)
                local function onMoveEnd()
                    blingSp:setPosition(chipSp:getContentSize().width/2,chipSp:getContentSize().height - blingSp:getContentSize().height/4 - 5)
                end
                local moveEndFunc=CCCallFunc:create(onMoveEnd)
                local acArr=CCArray:create()
                acArr:addObject(fadeInSpawn)
                acArr:addObject(fadeOutSpawn)
                acArr:addObject(delay)
                acArr:addObject(moveEndFunc)
                local seq=CCSequence:create(acArr)
                local repeatForever=CCRepeatForever:create(seq)
                blingSp:runAction(repeatForever)
            end

            local upFlag = tacticalVoApi:checkIfChipCanUp(tPos,j)
            if upFlag == true then
                local tipSp = CCSprite:createWithSpriteFrameName("NumBg.png")
                tipSp:setAnchorPoint(ccp(0.5,0.5))
                chipSp:addChild(tipSp)
                tipSp:setPosition(chipSp:getContentSize().width-5,chipSp:getContentSize().height-5)
            end

            local useBtnSize=G_getLS(24,16)
            if status == -1 then 
                local sNormal =GraySprite:createWithSpriteFrameName(btnPicNormal)
                local sSelected =GraySprite:createWithSpriteFrameName(btnPicDown)
                local sDisabled =GraySprite:createWithSpriteFrameName(btnPicDown)

                doItem = CCMenuItemSprite:create(sNormal, sSelected, sDisabled)  
                doItem:registerScriptTapHandler(doUpChip)
                
                local titleLb=GetTTFLabel(doStr,useBtnSize)
                titleLb:setAnchorPoint(ccp(0.5,0.5))
                titleLb:setPosition(getCenterPoint(doItem))
                doItem:addChild(titleLb)
                doItem:setTag(j)
            else
                doItem = GetButtonItem(btnPicNormal,btnPicDown,btnPicDown,doUpChip,j,doStr,useBtnSize)
            end
            doMenu = CCMenu:createWithItem(doItem)
            doMenu:setPosition(ccp(posX,posY - 75))
            doMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            doMenu:setTag(10+j)
            contentLayer:addChild(doMenu)
        end
        posX = posX + 180
    end
end

--设置对话框里的tableView
function tacticalMainTab2:initTableView()
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("adCommonBg.png",CCRect(318, 2, 2, 1),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.bottomHeight))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(tvBg)

    local nameBg=CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    nameBg:setAnchorPoint(ccp(0.5,1))
    nameBg:setPosition(G_VisibleSizeWidth/2,self.bottomHeight)
    self.bgLayer:addChild(nameBg)

    self.showChipTitle = GetTTFLabelWrap(getlocal("tactical_pos_chip",{self.showIndex}),G_t6,CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.showChipTitle:setAnchorPoint(ccp(0.5,0.5))
    self.showChipTitle:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2))
    nameBg:addChild(self.showChipTitle)

    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",getlocal("tactical_sub2_info_6"),"\n",getlocal("tactical_sub2_info_5"),"\n",getlocal("tactical_sub2_info_4"),"\n",getlocal("tactical_sub2_info_3"),"\n",getlocal("tactical_sub2_info_2"),"\n",getlocal("tactical_sub2_info_1"),"\n"};
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(G_VisibleSizeWidth-60,self.bottomHeight-nameBg:getContentSize().height/2))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBtn)


    local propX,propY = 60,self.bottomHeight-nameBg:getContentSize().height - 30
    for i=1,2 do
        local rSp = CCSprite:createWithSpriteFrameName(tacticalVoApi:getPropPic("r"..i))
        rSp:setScale(0.6)
        rSp:setAnchorPoint(ccp(0.5,0.5))
        rSp:setPosition(ccp(propX,propY))
        self.bgLayer:addChild(rSp)

        local rNumLb = GetTTFLabel(FormatNumber(tacticalVoApi:getPropNumByType("r"..i)),G_t5)
        rNumLb:setAnchorPoint(ccp(0,0.5))
        rNumLb:setPosition(ccp(propX+30,propY))
        rNumLb:setTag(100+i)
        self.bgLayer:addChild(rNumLb)

        propX = propX + 200
    end


    local tvH = propY-30
    local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,tvH))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(20, 0))
    self.bgLayer:addChild(tvBg)

    self.chipFragmentList=tacticalVoApi:getChipFragmentTbForShow(self.showIndex)
    local tvY = 10
    tvH = tvH - tvY*2
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,tvH),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,10))
    tvBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    local tVo = tacticalVoApi:getTacticalVoByPos(self.showIndex)
    local maxFlag = false
    if tVo then
        maxFlag = tVo:checkIfAllChipMaxQuality()
    end 
    local noStr
    if maxFlag == true then
        noStr = getlocal("tactical_chipAllMax")
    else
        noStr = getlocal("tactical_pos_chip_no")
    end

    self.noFragmentLb = GetTTFLabelWrap(noStr,G_getLS(G_t5,16),CCSizeMake(G_VisibleSizeWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noFragmentLb:setAnchorPoint(ccp(0.5,0.5))
    self.noFragmentLb:setPosition(ccp(G_VisibleSizeWidth/2,tvY + tvH/2))
    self.bgLayer:addChild(self.noFragmentLb)
    if self.chipFragmentList and SizeOfTable(self.chipFragmentList) > 0 then
        self.noFragmentLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tacticalMainTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.chipFragmentList then
            return math.ceil(SizeOfTable(self.chipFragmentList)/5)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth-40,120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local singleW = (G_VisibleSizeWidth-40)/5
        local startX = singleW/2
        --分解完成后的回调
        local function doCallBack()
            self:update(self.showIndex)
            if self.parent then
                self.parent:update(1)
            end
        end
        for i=1,5 do
            local fragmentIndex = idx * 5 + i            
            if fragmentIndex <= SizeOfTable(self.chipFragmentList) then
                local fragmentData = self.chipFragmentList[fragmentIndex]
                if fragmentData then
                    local fragmentId = fragmentData[1]
                    local ownNum = fragmentData[2]
                    local function gotoDecompose()
                        tacticalVoApi:showDecomposeDialog(self.layerNum+2,fragmentId,doCallBack)
                    end
                    local function cellClick(idx)
                        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            tacticalVoApi:showFragmentSDialog(self.layerNum+1,fragmentId,gotoDecompose)
                        end
                    end

                    local icon = tacticalVoApi:getChipFragmentIconById(fragmentId,cellClick)
                    icon:setAnchorPoint(ccp(0.5,1))
                    icon:setTag(fragmentIndex)
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    icon:setPosition(ccp(startX,120))
                    cell:addChild(icon)

                    local ownNumLb = GetTTFLabel("x"..FormatNumber(ownNum),G_t11)
                    ownNumLb:setAnchorPoint(ccp(1,0))
                    ownNumLb:setPosition(ccp(icon:getContentSize().width-5,5))
                    icon:addChild(ownNumLb)

                end
                startX = startX + singleW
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

--刷新tv(切换组件位)
function tacticalMainTab2:refresh()
    if self then
        if self.showChipTitle then
            self.showChipTitle:setString(getlocal("tactical_pos_chip",{self.showIndex}))
        end
        self.chipFragmentList=tacticalVoApi:getChipFragmentTbForShow(self.showIndex)
        if self.chipFragmentList and SizeOfTable(self.chipFragmentList) > 0 then
            self.noFragmentLb:setVisible(false)
        else
            self.noFragmentLb:setVisible(true)
            local tVo = tacticalVoApi:getTacticalVoByPos(self.showIndex)
            local maxFlag = false
            if tVo then
                maxFlag = tVo:checkIfAllChipMaxQuality()
            end 
            if maxFlag == true then
                self.noFragmentLb:setString(getlocal("tactical_chipAllMax"))
            else
                self.noFragmentLb:setString(getlocal("tactical_pos_chip_no"))
            end
        end
        if self.tv then
            self.tv:reloadData()
        end
    end
end

--芯片分解后、组件位升级/升星/升阶后、芯片激活/进阶后、
--tPos ==nil 刷新所有组件位  ~=nil 只刷新当前组件位
function tacticalMainTab2:update(tPos)
    if self then
        self:refresh()
        for i=1,2 do
            local rNumLb = tolua.cast(self.bgLayer:getChildByTag(100+i),"CCLabelTTF")
            if rNumLb then
                rNumLb:setString(FormatNumber(tacticalVoApi:getPropNumByType("r"..i)))
            end
        end
        for i=1,6 do
            if tPos == nil or tPos == i then
                local contentLayer = self.list[i]
                if contentLayer then
                    self:updateLv(i,contentLayer)
                    self:updateStar(i,contentLayer)
                    self:updateChip(i,contentLayer)
                end
            end
        end
    end
end

function tacticalMainTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil
    self.list = nil
    self.showIndex = nil
    self.bottomHeight = nil
    self.showChipTitle = nil
    self.chipFragmentList = nil
    self.noFragmentLb = nil
    self.tv = nil
end



