heroInfoNewPageListDialog={}

function heroInfoNewPageListDialog:new(heroVo,parent,layerNum,selectedIndex,heroVoList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parent=nil
    self.tankLayer=nil
    self.curTankTab=nil

    self.layerNum=layerNum
    self.heroVo=heroVo
    self.parent=parent
    self.selectedIndex=selectedIndex
    self.heroVoList=heroVoList

    -- require "luascript/script/config/gameconfig/abilityCfg"
     CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    return nc
end

-- function heroInfoNewPageListDialog:loadingData()
--     self:initLayer(self.layerNum,self.parent)
-- end

function heroInfoNewPageListDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    -- self.allTabs = {}
    -- local tbArr = {getlocal("tanke"),getlocal("jianjiche"),getlocal("zixinghuopao"),getlocal("huojianche")}
    -- local itemArr = CCArray:create()
    -- for k,v in pairs(tbArr) do
    --     local function tabSubClick(tag)
    --         return self:tabClick(tag)
    --     end
    --     local tabBtnItem = CCMenuItemImage:create("tabBtnSmall.png","tabBtnSmall_Selected.png","tabBtnSmall_Selected.png")
    --     tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    --     tabBtnItem:registerScriptTapHandler(tabSubClick)
    --     tabBtnItem:setTag(k)
    --     tabBtnItem:setScale(0.775)
    --     tabBtnItem:setPosition(ccp(10+tabBtnItem:getContentSize().width*0.775*(0.5+(k-1)*1.01),G_VisibleSizeHeight-120))
    --     self.allTabs[k]=tabBtnItem

    --     local lb=GetTTFLabelWrap(v,25,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --     lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
    --     lb:setColor(ccc3(283,247,255))
    --     lb:setTag(101)
    --     tabBtnItem:addChild(lb)

    --     itemArr:addObject(tabBtnItem)
    -- end
    -- local tabBtn = CCMenu:createWithArray(itemArr)
    -- tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    -- tabBtn:setPosition(0,0)
    -- self.bgLayer:addChild(tabBtn,3)

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    -- local mainBgSp = CCSprite:create("boatImage/pressedPkg/accessoryNew/accessoryMainBg.jpg")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- if G_isIphone5()==false then
    --     mainBgSp:setScaleY(0.83)
    -- end
    -- mainBgSp:setAnchorPoint(ccp(0.5,1))
    -- mainBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-151))
    -- self.bgLayer:addChild(mainBgSp)

    self:initTank()
    -- self:initDesc()

    -- local fontSize = 23
    -- if G_getCurChoseLanguage()=="ru" then
    --     fontSize = 20
    -- end
    -- local btnScale = 0.8
    -- local function bagHandler(tag,object)
    --     accessoryVoApi:showBagDialog(self.layerNum+1)
    -- end
    -- local bagItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",bagHandler,11,getlocal("accessory_title_3"),fontSize)
    -- bagItem:setScale(btnScale)
    -- bagItem:setPosition(ccp(20+bagItem:getContentSize().width*btnScale/2,60))
    
    -- local function shopHandler(tag,object)
    --     accessoryVoApi:showExchangeDialog(self.layerNum+1)
    -- end
    -- local shopItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",shopHandler,12,getlocal("code_gift"),fontSize)
    -- shopItem:setScale(btnScale)
    -- shopItem:setPosition(ccp(20+bagItem:getContentSize().width*btnScale+shopItem:getContentSize().width*btnScale/2+20,60))

    -- local function backHandler(tag,object)
    --     self:close()
    -- end
    -- local backItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",backHandler,13,getlocal("coverFleetBack"),fontSize)
    -- backItem:setScale(btnScale)
    -- backItem:setPosition(ccp(self.bgLayer:getContentSize().width-20-backItem:getContentSize().width*btnScale/2,60))

    -- local menu=CCMenu:createWithItem(bagItem)
    -- menu:addChild(shopItem)
    -- menu:addChild(backItem)
    -- menu:setPosition(ccp(0,0))
    -- menu:setTouchPriority(-(self.layerNum-1)*20-3)
    -- self.bgLayer:addChild(menu,1)

    -- local function dialogListener(event,data)
    --     local infoBtn=tolua.cast(self.bgLayer:getChildByTag(100),"CCMenu")
    --     if(data.type==1)then
    --         self.tankLayer:setEnabled(false)
    --         infoBtn:setVisible(false)
    --         infoBtn:setEnabled(false)
    --     else
    --         self.tankLayer:setEnabled(true)
    --         infoBtn:setVisible(true)
    --         infoBtn:setEnabled(true)
    --     end
    -- end
    -- self.dialogListener=dialogListener
    -- eventDispatcher:addEventListener("accessory.dialog.tankDetail",self.dialogListener)

    -- local function refreshListener(event,data)
    --     for k,v in pairs(data.type) do
    --         if(v==4)then
    --             self:refresh()
    --             break
    --         end
    --     end
    -- end
    -- self.refreshListener=refreshListener
    -- eventDispatcher:addEventListener("accessory.data.refresh",refreshListener)
    return self.bgLayer
end

function heroInfoNewPageListDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    -- for k,v in pairs(self.allTabs) do
    --     if v:getTag()==idx then
    --         v:setEnabled(false)
    --         local tabBtnItem = v
    --         local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(101),"CCLabelTTF")
    --         tabBtnLabel:setColor(G_ColorWhite)
    --     else
    --         v:setEnabled(true)
    --         local tabBtnItem = v
    --         local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(101),"CCLabelTTF")
    --         tabBtnLabel:setColor(G_TabLBColorGreen)
    --     end
    -- end

    for k,v in pairs(self.list) do
        if idx==k then
            self.tankLayer.page = k
            v:setVisible(true)
            v:setPosition(ccp(0,0))
        else
            v:setVisible(false)
            v:setPosition(ccp(99999,0))
        end
    end

    for k,v in pairs(self.dlist) do
        if idx==k then
            v.isShow = true
        else
            if v.open==true then
                v:switchShowDetail()
            end
            v.isShow = false
        end
    end
end

function heroInfoNewPageListDialog:initTank()
    self.list={}
    self.dlist={}
    require "luascript/script/game/scene/gamedialog/heroNewDialog/heroInfoNewDialog"
    -- require "luascript/script/game/scene/gamedialog/accessory/new/accessoryDialogTankNew"
    for i=1,#self.heroVoList do
        local td=heroInfoNewDialog:new(self.heroVo,self,self.heroVoList)
        local tbArr={}
        local dialog=td:init(self.layerNum,i)
        -- sceneGame:addChild(dialog,self.layerNum+1)
        -- local atDialog=accessoryDialogTank:new(self)
        -- local layer=atDialog:init(self.layerNum,i)
        self.bgLayer:addChild(dialog,1)
        if i==1 then
            dialog:setPosition(ccp(0,0))
        else
            dialog:setPosition(ccp(99999,0))
            dialog:setVisible(false)
        end

        self.list[i]=dialog
        self.dlist[i]=td
    end
    require "luascript/script/componet/pageDialog"
    self.tankLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    local function onPage(topage)
        self.curTankTab.isShow=false
        self.curTankTab=self.dlist[topage]
        self.curTankTab.isShow=true
        if(self.curTankTab.needRefresh and self.curTankTab.refresh)then
            self.curTankTab:refreshUI()
        end
        -- 点击页签，显示layer
        self:tabClick(topage)
    end
    -- local tankHeight=256
    -- if(G_isIphone5()==false)then
    --     tankHeight=tankHeight*0.9
    -- end
    local posY=G_VisibleSizeHeight - 465
    if G_isIphoneX()==true then
        posY=G_VisibleSizeHeight/2
    elseif G_isIphone5()==false then
        posY = G_VisibleSizeHeight - 415
    end
    local leftBtnPos=ccp(15,posY)
    local rightBtnPos=ccp(self.bgLayer:getContentSize().width-15,posY)
    self.tankLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,0),self.layerNum,page,self.list,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,{x=40+560/2,y=110+(G_VisibleSizeHeight-715-110)+715/2,width=560,height=715},"acc_left_btn.png")
    self.curTankTab=self.dlist[1]
    self.curTankTab.isShow=true

    self:tabClick(self.selectedIndex,false)
end

function heroInfoNewPageListDialog:initPageFlag()
    self.pageFlagPosXTb={G_VisibleSizeWidth/2-90,G_VisibleSizeWidth/2-30,G_VisibleSizeWidth/2+30,G_VisibleSizeWidth/2+90}
    local tankHeight=256
    if(G_isIphone5()==false and G_isIphoneX()==false)then
        tankHeight=tankHeight*0.9
    end
    local posY=G_VisibleSizeHeight - 250 - tankHeight - 80 - 20
    for i=1,4 do
        local pageFlag=CCSprite:createWithSpriteFrameName("circlenormal.png")
        pageFlag:setPosition(ccp(self.pageFlagPosXTb[i],(G_VisibleSizeHeight-160)/3+80))
        self.bgLayer:addChild(pageFlag,1)
    end

    self.curPageFlag=CCSprite:createWithSpriteFrameName("circleSelect.png")
    self.curPageFlag:setPosition(ccp(self.pageFlagPosXTb[1],posY))
    self.bgLayer:addChild(self.curPageFlag,2)
end

function heroInfoNewPageListDialog:hidePageLayer()
    if self and self.tankLayer then
        if self.tankLayer.hide then
            self.tankLayer:hide()
        end
    end
end
function heroInfoNewPageListDialog:showPageLayer()
    if self and self.tankLayer then
        if self.tankLayer.show then
            self.tankLayer:show()
        end
    end
end

function heroInfoNewPageListDialog:initDesc()
    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local tabStr={};
        local tabColor ={};
        local td=smallDialog:new()
        tabStr = {"\n",getlocal("accessory_desc"),"\n"}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorYellow,nil})
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    local infoItem = GetButtonItem("ladder_info_btn.png","ladder_info_btn_down.png","ladder_info_btn_down.png",showInfo,11,nil,nil)
    infoItem:setScale(0.8)
    infoItem:setAnchorPoint(ccp(1,1))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setTag(100)
    infoBtn:setAnchorPoint(ccp(1,0.5))
    if G_isIphone5()==true or G_isIphoneX() == true then
        infoBtn:setPosition(ccp(G_VisibleSizeWidth-10,G_VisibleSizeHeight - 175))
    else
        infoBtn:setPosition(ccp(G_VisibleSizeWidth-10,G_VisibleSizeHeight - 165))
    end
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3);
    self.bgLayer:addChild(infoBtn,3);
end

function heroInfoNewPageListDialog:refresh()
    if self.dlist then
        for k,v in pairs(self.dlist) do
            if(v~=nil)then
                if(v.isShow)then
                    v:refresh()
                else
                    v.needRefresh=true
                end
            end
        end
    end
    self.parent:refresh()
end

function heroInfoNewPageListDialog:close()
    self.parent:close()
end

function heroInfoNewPageListDialog:dispose()

    -- eventDispatcher:removeEventListener("accessory.data.refresh",self.refreshListener)
    -- eventDispatcher:removeEventListener("accessory.dialog.tankDetail",self.dialogListener)

    if self.dlist then
        for k,v in pairs(self.dlist) do
            if v and v.dispose then
                v:dispose()
            end
        end
    end
    if self and self.tankLayer and self.tankLayer.dispose then
        self.tankLayer:dispose()
    end
    self.list=nil
    self.dlist=nil
    self.tankLayer=nil
    self.curTankTab=nil
    self.bgLayer=nil
    self.layerNum=nil
end


