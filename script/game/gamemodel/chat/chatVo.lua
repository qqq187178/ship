chatVo={}
function chatVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--index			计数器 设置tag标记,点击显示聊天信息时 取数据用
--type			在哪个标签显示类型 1.世界 2.私聊 3.联盟
--subType		内容显示的频道类型	1.世界 2.私聊 3.联盟 4.系统 5.GM
--contentType	内容类型 1.聊天信息 2.战报 3.系统消息  (4.游戏数据更新，不存)
--content		聊天信息内容
--sender			发送者id
--senderName		发送者昵称
--reciver			接收者id
--reciverName		接收者昵称
--params		参数，需要什么传什么
--					1.uid	id
--					2.name	昵称
--					3.level	等级
--					4.rank	军衔
--					5.power 战力
--					6.pic	头像
--msgData		聊天内容数据，前台显示需要
--time			时间
--waitFlag      信息标识（0 确认发出  1 未确认发出 2 确认未发出  (2) 3 已重发，不可再次重发）
function chatVo:initWithData(index,type,subType,contentType,content,sender,senderName,reciver,reciverName,params,msgData,time,waitFlag)
	self.index=index
	self.type=type
	self.subType=subType
	self.contentType=contentType
	self.content=content
	self.originalContent = content--保留最初得到的聊天内容，用于检索同一条有多个的情况，因为一旦有表情经过了翻译，检索不到
	self.sender=sender
	self.senderName=senderName
	self.reciver=reciver
	self.reciverName=reciverName
	self.params=params
	self.msgData=msgData
	self.time=time
	self.publicType=params.publicType

	--[[
	if G_isShowChatLook() and self.content then
		-- 获取表情总数
	    local chatLookCount = G_getChatLookCount()
        for index=1,chatLookCount do
			self.content=string.gsub(self.content,"#"..index.."#","#"..getlocal("chat_look_name_"..index).."#")
			self.content=string.gsub(self.content,"#"..index.." #","#"..getlocal("chat_look_name_"..index).."#")
			self.content=string.gsub(self.content,"# "..index.."#","#"..getlocal("chat_look_name_"..index).."#")
			self.content=string.gsub(self.content,"# "..index.." #","#"..getlocal("chat_look_name_"..index).."#")
		end
	end
	--]]

	if(params and params.transData)then
		local theTransData = G_clone(params.transData)
		if G_isShowChatLook()  then
			-- 获取表情总数
		    local chatLookCount = G_getChatLookCount()
		    for k,v in pairs(theTransData) do
				if v then
					local currentV = v
                    for index=1,chatLookCount do
						currentV=string.gsub(currentV,"#"..index.."#","#"..getlocal("chat_look_name_"..index).."#")
						currentV=string.gsub(currentV,"#"..index.." #","#"..getlocal("chat_look_name_"..index).."#")
						currentV=string.gsub(currentV,"# "..index.."#","#"..getlocal("chat_look_name_"..index).."#")
						currentV=string.gsub(currentV,"# "..index.." #","#"..getlocal("chat_look_name_"..index).."#")
					end
					if currentV ~= nil then
						theTransData[k] = currentV
					end
				end
			end
	    end
		self.translateContent=theTransData
		-- self.translateContent=params.transData
		self.showTranslate=true
	else
		self.translateContent=nil
		self.showTranslate=false
	end
	self.nativeLanguage=nil
	self.waitFlag = waitFlag or 0
end

function chatVo:getParams()
	local tb={self.index,self.type,self.subType,self.contentType,self.content,self.sender,self.senderName,self.reciver,self.reciverName,self.params,self.msgData,self.time,0}
	tb=G_clone(tb)
	tb[11].color=nil
	return tb
end

function chatVo:initChatVo(tb)
	self:initWithData(tb[1],tb[2],tb[3],tb[4],tb[5],tb[6],tb[7],tb[8],tb[9],tb[10],tb[11],tb[12],tb[13])
end
