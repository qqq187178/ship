-- 好友界面点击玩家弹出信息面板
newFriendInfoSD=newSmallDialog:new()

function newFriendInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.friendData = nil

    G_ap("boatImage/newUI2/newUI_alliance")
    return nc
end

-- 同步其它参数 重写此方法就行
function newFriendInfoSD:initOtherParams(params)
    self.friendData = params.friendData
    self.operateCallBack = params.operateCallBack
end

-- 初始化内容，继承之后重写这个方法就行
function newFriendInfoSD:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local vo = self.friendData

    if vo.pic then
        local params = {}
        params.posX = 30
        params.headWidth = 80
        params.posY = bgHeight - 40
        params.parent = self.contentBg
        params.pic = vo.pic
        if vo.pic2 == nil then
            vo.pic2 = {}
        end
        params.border = vo.pic2[1] or ""
        params.add = vo.pic2[2] or ""
        G_addPhotoCommon(params)
    end

    local posX = 140
    local lbWidth = 350
    G_addWrapLb(self.contentBg, ccp(posX,bgHeight-30), vo.nickname, 20, lbWidth,{anchorCcp=ccp(0,1)})
    G_addWrapLb(self.contentBg, ccp(posX,bgHeight-40-40), G_LV()..vo.level..getlocal("ac_zjdz_lab5",{playerVoApi:getRankName(vo.rank)}), 20, lbWidth,{anchorCcp=ccp(0,1)})
    G_addWrapLb(self.contentBg, ccp(posX,bgHeight-40-40-40-10), getlocal("player_message_info_power").." "..FormatNumber(vo.fc), 20, lbWidth,{anchorCcp=ccp(0,1)})

    local menu=CCMenu:create() 
    menu:setPosition(0,0)
    menu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(menu)

    local btnNum = 2
    if tonumber(vo.uid)~=playerVoApi:getUid() then
        btnNum = btnNum + 1
    end

    if bagVoApi:isShowSearchBtn()==true then
        btnNum = btnNum + 1
    end

    local posXTb = G_getIconSequencePosx(2,bgWidth/btnNum,bgWidth/2,btnNum)
    local posY = 60
    local btnIdx = 1

    local function leftHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local lyNum=self.layerNum+2
        require "luascript/script/game/scene/gamedialog/emailDetailDialog"
        local td=emailDetailDialog:new(lyNum,nil,nil,vo.nickname,nil,nil,nil,nil,vo.uid)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("email_write"),false,self.layerNum+2)
        sceneGame:addChild(dialog,lyNum)
        self:close()
    end
      
    local emailItem=GetButtonItem6("newUI_alliance_emailBtn.png",leftHandler)
    emailItem:setPosition(posXTb[btnIdx],posY)
    menu:addChild(emailItem)
    btnIdx = btnIdx + 1

    local function rightHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        chatVoApi:showChatDialog(self.layerNum+1,nil,true,vo.nickname,nil,tonumber(vo.uid))
        self:closeNew()
    end
      
    local chatItem=GetButtonItem6("newUI_alliance_chatBtn.png",rightHandler)
    chatItem:setPosition(posXTb[btnIdx],posY)
    menu:addChild(chatItem)
    btnIdx = btnIdx + 1

    if tonumber(vo.uid)~=playerVoApi:getUid() then

        local isMyFriend = friendMailVoApi:isMyFriend(vo.uid)

        local function callHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.operateCallBack then
                self.operateCallBack()
            end
            self:closeNew()
        end

        local callItem=GetButtonItem6(isMyFriend == true and "ui22_btnDeleteFriend.png" or "ui22_btnAddFriend.png",callHandler)
        callItem:setPosition(posXTb[btnIdx],posY)
        menu:addChild(callItem)
        btnIdx = btnIdx + 1
    end

    -- 是否显示雷达道具按钮
    if bagVoApi:isShowSearchBtn()==true then
        local function showSelectSmallDialog()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            bagVoApi:showSelectSearchSmallDialog(vo.nickname,self.layerNum+1)
        end
        local raidItem=GetButtonItem6("ui22_btnraid.png",showSelectSmallDialog)
        raidItem:setPosition(posXTb[btnIdx],posY)
        menu:addChild(raidItem)
        btnIdx = btnIdx + 1
    end
    
end

function newFriendInfoSD:dispose( ... )
    G_rp("boatImage/newUI2/newUI_alliance")
end

